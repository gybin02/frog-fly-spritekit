#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

xcodegen generate
xcodebuild -scheme FrogFlyGame \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -configuration Debug build \
  CODE_SIGNING_ALLOWED=NO \
  | tail -5

APP=$(find "${HOME}/Library/Developer/Xcode/DerivedData" -name 'FrogFlyGame.app' -path '*/Build/Products/Debug-iphonesimulator/*' 2>/dev/null | head -1)

if [[ -z "$APP" ]]; then
  echo "FAIL: FrogFlyGame.app not found"
  exit 1
fi

echo "APP=$APP"
ls -la "$APP" | grep -E 'zzsc\.mp3|\.png' || true

REQUIRED=(zzsc.mp3 bg_light.png bg_dark.png frog_light.png frog_dark.png tongue_light.png tongue_dark.png fly.png pupil.png)
for f in "${REQUIRED[@]}"; do
  if [[ -f "$APP/$f" ]]; then
    echo "OK: $f at bundle root"
  else
    echo "FAIL: $f not at bundle root"
    exit 1
  fi
done

if [[ -d "$APP/Resources" ]] && [[ -n "$(ls -A "$APP/Resources" 2>/dev/null)" ]]; then
  echo "FAIL: resources incorrectly nested in Resources/ subdirectory"
  exit 1
fi

echo "All bundle resource checks passed."
