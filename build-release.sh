#!/bin/bash
# Builds a universal (arm64 + x86_64) "Share VPN.app", ad-hoc signs it and zips it into dist/.
# Usage: bash build-release.sh [version]     (default: version from Info.plist)
set -e
cd "$(dirname "$0")"
VERSION="${1:-$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Info.plist)}"
APP="Share VPN.app"
B=$(mktemp -d)
mkdir -p "$B/$APP/Contents/MacOS" "$B/$APP/Contents/Resources" dist

for arch in arm64 x86_64; do
  swiftc -O -swift-version 5 -parse-as-library -target "$arch-apple-macos14.0" \
    ShareVPN.swift -o "$B/ShareVPN-$arch" 2>&1 | grep -v "legacy driver" || true
done
lipo -create "$B/ShareVPN-arm64" "$B/ShareVPN-x86_64" -o "$B/$APP/Contents/MacOS/ShareVPN"
cp Info.plist "$B/$APP/Contents/Info.plist"
cp share-vpn.sh assets/AppIcon.icns "$B/$APP/Contents/Resources/"
chmod 755 "$B/$APP/Contents/Resources/share-vpn.sh"
codesign --force --deep -s - "$B/$APP" 2>/dev/null

ZIP="dist/Share-VPN-$VERSION.zip"
DMG="dist/Share-VPN-$VERSION.dmg"
rm -f "$ZIP" "$DMG"
ditto -c -k --keepParent "$B/$APP" "$ZIP"

# Disk image with the app and an Applications shortcut (drag the app onto it)
STAGE=$(mktemp -d)
cp -R "$B/$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
hdiutil create -quiet -volname "Share VPN" -srcfolder "$STAGE" -ov -format UDZO "$DMG"
rm -rf "$STAGE" "$B"

echo "Built $ZIP and $DMG"
shasum -a 256 "$ZIP" "$DMG"
