#!/bin/bash
# Regenerates AppIcon.icns and icon.png from make-icon.swift.
# Usage: bash assets/make-icon.sh
set -e
cd "$(dirname "$0")"
T=$(mktemp -d)
swiftc -O make-icon.swift -o "$T/make-icon" 2>&1 | grep -v "legacy driver" || true
"$T/make-icon" "$T/base.png"
S="$T/AppIcon.iconset"; mkdir "$S"
for s in 16 32 128 256 512; do
  sips -z $s $s "$T/base.png" --out "$S/icon_${s}x${s}.png" >/dev/null
  sips -z $((s * 2)) $((s * 2)) "$T/base.png" --out "$S/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$S" -o AppIcon.icns
sips -z 256 256 "$T/base.png" --out icon.png >/dev/null
rm -rf "$T"
echo "Wrote assets/AppIcon.icns and assets/icon.png"
