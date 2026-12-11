#!/usr/bin/env bash
# Capture screenshots and screen recordings of SwiftUI / AppKit / UIKit apps.
# Runs on the user's Mac (e.g. through the desktop app's device shell), NOT in a Linux workspace.
#
#   mac_capture.sh ios-run   <-project X.xcodeproj | -workspace X.xcworkspace> <scheme> [simulator name]
#   mac_capture.sh ios-shot  <out.png> [light|dark]
#   mac_capture.sh ios-rec   <out.mp4> <seconds>
#   mac_capture.sh ios-text  <size>        # xSmall..xxxLarge, accessibility-extra-extra-extra-large
#   mac_capture.sh mac-run   <-project X.xcodeproj | -workspace X.xcworkspace> <scheme>
#   mac_capture.sh mac-shot  <AppName> <out.png>
#   mac_capture.sh mac-rec   <AppName> <out.mov> <seconds>
#
# Needs Xcode command line tools. mac-shot / mac-rec need Screen Recording and Accessibility
# permission for the terminal/app that runs this script (System Settings > Privacy & Security).
# Turn recordings into a reviewable grid with contact_sheet.py --video.
set -euo pipefail
cmd=${1:-}; shift || true
DERIVED=${DERIVED:-/tmp/nad-build}

case "$cmd" in
  ios-run)
    kind=$1; container=$2; scheme=$3; sim=${4:-"iPhone 16 Pro"}
    xcrun simctl boot "$sim" 2>/dev/null || true
    open -a Simulator
    xcodebuild "$kind" "$container" -scheme "$scheme" -configuration Debug \
      -destination "platform=iOS Simulator,name=$sim" -derivedDataPath "$DERIVED" build -quiet
    app=$(find "$DERIVED/Build/Products" -name "*.app" -path "*iphonesimulator*" -maxdepth 3 | head -1)
    bundle=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$app/Info.plist")
    xcrun simctl install booted "$app"
    xcrun simctl terminate booted "$bundle" 2>/dev/null || true
    xcrun simctl launch booted "$bundle"
    echo "launched $bundle on $sim"
    ;;
  ios-shot)
    out=$1; scheme=${2:-}
    [ -n "$scheme" ] && xcrun simctl ui booted appearance "$scheme" && sleep 1
    xcrun simctl io booted screenshot "$out"
    ;;
  ios-rec)
    out=$1; secs=$2
    xcrun simctl io booted recordVideo --codec=h264 --force "$out" & pid=$!
    sleep "$secs"; kill -INT $pid; wait $pid 2>/dev/null || true
    echo "recorded $out"
    ;;
  ios-text)
    xcrun simctl ui booted content_size "$1"
    ;;
  mac-run)
    kind=$1; container=$2; scheme=$3
    xcodebuild "$kind" "$container" -scheme "$scheme" -configuration Debug \
      -destination "platform=macOS" -derivedDataPath "$DERIVED" build -quiet
    app=$(find "$DERIVED/Build/Products/Debug" -name "*.app" -maxdepth 1 | head -1)
    open "$app"; sleep 2; echo "opened $app"
    ;;
  mac-shot|mac-rec)
    name=$1; out=$2
    osascript -e "tell application \"$name\" to activate" >/dev/null; sleep 0.6
    rect=$(osascript -e "tell application \"System Events\" to tell (first process whose name is \"$name\") to get {position, size} of front window" | tr -d ' ')
    IFS=, read -r x y w h <<<"$rect"
    if [ "$cmd" = mac-shot ]; then
      screencapture -x -R"$x,$y,$w,$h" "$out"
    else
      screencapture -x -v -V "$3" -R"$x,$y,$w,$h" "$out"
    fi
    echo "captured $out ($w x $h)"
    ;;
  *)
    sed -n '2,15p' "$0"; exit 1;;
esac
