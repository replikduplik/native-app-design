#!/usr/bin/env python3
"""Tile frames into one labelled contact sheet so motion can be reviewed in a single image.

Usage:
  contact_sheet.py --frames DIR_OR_GLOB... --out sheet.png [--cols 6] [--width 320]
  contact_sheet.py --video clip.mp4 --fps 30 --start 0 --duration 1.0 --out sheet.png

With --video, frames are extracted with ffmpeg first (needs ffmpeg on PATH).
Add --crop x,y,w,h to zoom on one control. Each tile is labelled with its index and, for video, its timestamp in ms.
"""
import argparse
import glob
import os
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw


def collect(patterns):
    files = []
    for p in patterns:
        if os.path.isdir(p):
            files += sorted(glob.glob(os.path.join(p, "*.png")) + glob.glob(os.path.join(p, "*.jpg")))
        else:
            files += sorted(glob.glob(p))
    return files


def extract(video, fps, start, duration, tmp):
    cmd = ["ffmpeg", "-loglevel", "error", "-ss", str(start), "-i", video]
    if duration:
        cmd += ["-t", str(duration)]
    cmd += ["-vf", f"fps={fps}", os.path.join(tmp, "f_%04d.png")]
    subprocess.run(cmd, check=True)
    return sorted(glob.glob(os.path.join(tmp, "f_*.png")))


def build(files, out, cols, width, labels, crop=None):
    if not files:
        sys.exit("no frames found")
    first = Image.open(files[0])
    if crop:
        first = first.crop(crop)
    scale = width / first.width
    h = int(first.height * scale)
    pad, bar = 6, 18
    rows = (len(files) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * (width + pad) + pad, rows * (h + bar + pad) + pad), (40, 40, 40))
    draw = ImageDraw.Draw(sheet)
    for i, f in enumerate(files):
        im = Image.open(f).convert("RGB")
        if crop:
            im = im.crop(crop)
        im = im.resize((width, h))
        x = pad + (i % cols) * (width + pad)
        y = pad + (i // cols) * (h + bar + pad)
        sheet.paste(im, (x, y + bar))
        draw.text((x + 2, y + 3), labels[i], fill=(230, 230, 230))
    sheet.save(out)
    print(f"{out}: {len(files)} frames, {cols} cols")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--frames", nargs="*")
    ap.add_argument("--video")
    ap.add_argument("--fps", type=float, default=30)
    ap.add_argument("--start", type=float, default=0)
    ap.add_argument("--duration", type=float)
    ap.add_argument("--out", required=True)
    ap.add_argument("--cols", type=int, default=6)
    ap.add_argument("--width", type=int, default=320)
    ap.add_argument("--crop", help="x,y,w,h in source pixels, to zoom on one control")
    ap.add_argument("--max", type=int, default=48, help="cap on tiles; frames are sampled evenly")
    a = ap.parse_args()

    with tempfile.TemporaryDirectory() as tmp:
        if a.video:
            files = extract(a.video, a.fps, a.start, a.duration, tmp)
            labels = [f"#{i} {int(a.start * 1000 + i * 1000 / a.fps)}ms" for i in range(len(files))]
        else:
            files = collect(a.frames or [])
            labels = [f"#{i} {os.path.basename(f)}"[:40] for i in range(len(files))]
        if len(files) > a.max:
            step = len(files) / a.max
            idx = [int(i * step) for i in range(a.max)]
            files, labels = [files[i] for i in idx], [labels[i] for i in idx]
        crop = None
        if a.crop:
            x, y, w, h = (int(v) for v in a.crop.split(","))
            crop = (x, y, x + w, y + h)
        build(files, a.out, a.cols, a.width, labels, crop)


if __name__ == "__main__":
    main()
