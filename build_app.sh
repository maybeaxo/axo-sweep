#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release --product Sweep
bin="$(swift build -c release --show-bin-path)"
bundle="AXO Sweep.app"
mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources" .build/Sweep.iconset
swift Tools/Icon.swift
iconutil -c icns .build/Sweep.iconset -o "$bundle/Contents/Resources/Sweep.icns"
cp Tools/Info.plist "$bundle/Contents/Info.plist"
cp "$bin/Sweep" "$bundle/Contents/MacOS/Sweep"
plutil -lint "$bundle/Contents/Info.plist"
codesign --force --sign - --timestamp=none "$bundle"
codesign --verify --strict "$bundle"
printf 'Ready  %s/%s\n' "$PWD" "$bundle"
