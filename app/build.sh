#!/bin/sh
# Baut "build/Scroll Boost.app"
set -e
cd "$(dirname "$0")"
APP="build/Scroll Boost.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp AppIcon.icns "$APP/Contents/Resources/"
cp Info.plist "$APP/Contents/Info.plist"
swiftc -O -swift-version 5 -parse-as-library -target "$(uname -m)-apple-macos13.0" Core.swift App.swift -o "$APP/Contents/MacOS/ScrollBoost"
# Immer mit demselben Zertifikat signieren, sonst verliert macOS bei jeder
# neuen Version die erteilte Berechtigung. Ad-hoc-Signatur deshalb nicht als Ersatz.
IDENTITY=$(security find-identity -v -p codesigning | awk '/Apple Development/ {print $2; exit}')
if [ -z "$IDENTITY" ]; then
    echo "Kein Apple-Development-Zertifikat gefunden (in Xcode unter Settings → Accounts anlegen)." >&2
    exit 1
fi
codesign --force --sign "$IDENTITY" "$APP"
echo "Gebaut: $PWD/$APP"
