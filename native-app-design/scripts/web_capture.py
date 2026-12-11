#!/usr/bin/env python3
"""Screenshot and record interactions of a web-rendered UI (HTML mock, React Native Web,
Flutter web build, Tauri/Electron frontend dev server) with Playwright.

Usage:
  web_capture.py --url http://localhost:5173 --out OUTDIR [--viewport 390x844] [--scheme dark]
                 [--steps "wait:500; shot:rest; down:#save; wait:120; shot:pressed; up; wait:900; shot:done"]
                 [--video]

Steps (separated by ';'):
  shot:NAME        full-viewport PNG -> OUTDIR/NAME.png
  hover:SEL        move the pointer over the element
  down:SEL         move to the element and press the mouse button (held)
  up               release the mouse button
  click:SEL        click
  type:SEL=TEXT    fill a field
  key:KEY          press a key, e.g. key:Meta+K
  wait:MS          wait milliseconds
  drag:SEL=DX,DY   press on SEL, move by DX,DY in 12 steps, release (gesture test)

With --video the whole session is recorded to OUTDIR/session.webm; run contact_sheet.py
--video on it to see motion frame by frame. Uses the system Chrome (channel="chrome") when
present, otherwise Playwright's bundled Chromium.
"""
import argparse
import os
import shutil
import sys

from playwright.sync_api import sync_playwright


def center(page, sel):
    box = page.locator(sel).first.bounding_box()
    if not box:
        sys.exit(f"element not visible: {sel}")
    return box["x"] + box["width"] / 2, box["y"] + box["height"] / 2


def run_steps(page, steps, out):
    for raw in [s.strip() for s in steps.split(";") if s.strip()]:
        op, _, arg = raw.partition(":")
        if op == "shot":
            page.screenshot(path=os.path.join(out, f"{arg or 'shot'}.png"))
        elif op == "hover":
            page.mouse.move(*center(page, arg))
        elif op == "down":
            page.mouse.move(*center(page, arg))
            page.mouse.down()
        elif op == "up":
            page.mouse.up()
        elif op == "click":
            page.locator(arg).first.click()
        elif op == "type":
            sel, _, text = arg.partition("=")
            page.locator(sel).first.fill(text)
        elif op == "key":
            page.keyboard.press(arg)
        elif op == "wait":
            page.wait_for_timeout(int(arg))
        elif op == "drag":
            sel, _, d = arg.partition("=")
            dx, dy = (float(v) for v in d.split(","))
            x, y = center(page, sel)
            page.mouse.move(x, y)
            page.mouse.down()
            page.mouse.move(x + dx, y + dy, steps=12)
            page.mouse.up()
        else:
            sys.exit(f"unknown step: {raw}")


def main():
    ap = argparse.ArgumentParser()
    src = ap.add_mutually_exclusive_group(required=True)
    src.add_argument("--url")
    src.add_argument("--file", help="local HTML file")
    ap.add_argument("--out", required=True)
    ap.add_argument("--viewport", default="1280x800")
    ap.add_argument("--scale", type=float, default=2)
    ap.add_argument("--scheme", choices=["light", "dark"], default="light")
    ap.add_argument("--reduced-motion", action="store_true")
    ap.add_argument("--steps", default="wait:400; shot:rest")
    ap.add_argument("--video", action="store_true")
    a = ap.parse_args()

    os.makedirs(a.out, exist_ok=True)
    w, h = (int(v) for v in a.viewport.lower().split("x"))
    url = a.url or "file://" + os.path.abspath(a.file)

    with sync_playwright() as p:
        try:
            browser = p.chromium.launch(channel="chrome")
        except Exception:
            browser = p.chromium.launch()
        ctx_args = dict(viewport={"width": w, "height": h}, device_scale_factor=a.scale,
                        color_scheme=a.scheme,
                        reduced_motion="reduce" if a.reduced_motion else "no-preference")
        if a.video:
            ctx_args["record_video_dir"] = a.out
            ctx_args["record_video_size"] = {"width": w, "height": h}
        ctx = browser.new_context(**ctx_args)
        page = ctx.new_page()
        errors = []
        page.on("console", lambda m: errors.append(m.text) if m.type == "error" else None)
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.goto(url, wait_until="networkidle")
        run_steps(page, a.steps, a.out)
        video = page.video.path() if a.video else None
        ctx.close()
        browser.close()
        if video:
            dest = os.path.join(a.out, "session.webm")
            shutil.move(video, dest)
            print("video:", dest)
    for e in errors:
        print("console error:", e)
    print("done:", a.out)


if __name__ == "__main__":
    main()
