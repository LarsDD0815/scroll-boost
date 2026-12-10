#!/bin/sh
# Baut "build/Scroll Boost.app" (Apple Silicon und Intel).
#   SIGN_IDENTITY  Zertifikat zum Signieren (Standard: erstes "Apple Development")
#   SIGN_FLAGS     zusätzliche codesign-Optionen (nutzt release.sh)
set -eu
cd "$(dirname "$0")/.."

APP="build/Scroll Boost.app"
ARCHS="--arch arm64 --arch x86_64"

# shellcheck disable=SC2086
swift build -c release $ARCHS
# shellcheck disable=SC2086
BIN=$(swift build -c release $ARCHS --show-bin-path)

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN/ScrollBoost" "$APP/Contents/MacOS/"
cp Resources/Info.plist "$APP/Contents/"
cp Resources/AppIcon.icns Resources/Lizenz.txt Resources/Datenschutz.txt "$APP/Contents/Resources/"

# Immer mit demselben Zertifikat signieren, sonst verliert macOS bei jeder
# neuen Version die erteilte Berechtigung.
IDENTITY=${SIGN_IDENTITY:-$(security find-identity -v -p codesigning | awk '/Apple Development/ {print $2; exit}')}
if [ -z "$IDENTITY" ]; then
    echo "Kein Apple-Development-Zertifikat gefunden (in Xcode unter Settings → Accounts anlegen)." >&2
    exit 1
fi
# shellcheck disable=SC2086
codesign --force --sign "$IDENTITY" ${SIGN_FLAGS:-} "$APP"
echo "Gebaut: $PWD/$APP"
