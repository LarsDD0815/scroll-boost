#!/bin/sh
# Builds "build/Scroll Boost.app" (Apple Silicon and Intel).
#   SIGN_IDENTITY  signing certificate (default: first "Apple Development");
#                  "-" signs ad-hoc (no certificate needed, used by GitHub Actions)
#   SIGN_FLAGS     additional codesign options (used by release.sh)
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
cp Resources/AppIcon.icns Resources/Privacy.txt "$APP/Contents/Resources/"
cp LICENSE "$APP/Contents/Resources/License.txt"
cp NOTICE "$APP/Contents/Resources/NOTICE.txt"

# Always sign with the same certificate, otherwise macOS drops the granted
# permission with every new version.
IDENTITY=${SIGN_IDENTITY-$(security find-identity -v -p codesigning | awk '/Apple Development/ {print $2; exit}')}
if [ -z "$IDENTITY" ]; then
    echo "No Apple Development certificate found (create one in Xcode under Settings → Accounts)." >&2
    exit 1
fi
# shellcheck disable=SC2086
codesign --force --sign "$IDENTITY" ${SIGN_FLAGS:-} "$APP"
echo "Built: $PWD/$APP"
