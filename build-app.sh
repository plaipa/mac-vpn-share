#!/bin/bash
# Builds "Share VPN.app" (SwiftUI) from the sources in this folder and installs it to /Applications.
# Usage: bash build-app.sh
set -e
cd "$(dirname "$0")"
APP="Share VPN.app"
TMP=$(mktemp -d)
mkdir -p "$TMP/$APP/Contents/MacOS" "$TMP/$APP/Contents/Resources"
swiftc -O -swift-version 5 -parse-as-library ShareVPN.swift -o "$TMP/$APP/Contents/MacOS/ShareVPN" 2>&1 | grep -v "legacy driver" || true
[ -x "$TMP/$APP/Contents/MacOS/ShareVPN" ] || { echo "Compile failed"; exit 1; }
cp Info.plist "$TMP/$APP/Contents/Info.plist"
cp share-vpn.sh assets/AppIcon.icns "$TMP/$APP/Contents/Resources/"
chmod 755 "$TMP/$APP/Contents/Resources/share-vpn.sh"
codesign --force --deep -s - "$TMP/$APP" 2>/dev/null
rm -rf "/Applications/$APP"
cp -R "$TMP/$APP" /Applications/
rm -rf "$TMP"
echo "Installed /Applications/$APP"
