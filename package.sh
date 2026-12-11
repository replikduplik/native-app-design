#!/usr/bin/env bash
# Rebuild dist/native-app-design.zip (the file people upload to Claude) from the skill folder.
set -euo pipefail
cd "$(dirname "$0")"
rm -f dist/native-app-design.zip
find native-app-design -name '__pycache__' -prune -exec rm -rf {} +
zip -qr dist/native-app-design.zip native-app-design
echo "dist/native-app-design.zip updated"
