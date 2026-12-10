#!/bin/sh
# Optional local release: signed with a Developer ID certificate, notarized by Apple,
# and zipped. Publishes nothing by itself. Without an Apple Developer
# account use the GitHub Actions release workflow instead (ad-hoc signed).
# Prerequisites: see docs/RELEASING.md
set -eu
cd "$(dirname "$0")/.."

PLIST=Resources/Info.plist
NOTARY_PROFILE=${NOTARY_PROFILE:-scrollboost}
VERSION=$(plutil -extract CFBundleShortVersionString raw "$PLIST")

fail() { echo "Aborted: $1" >&2; exit 1; }

IDENTITY=$(security find-identity -v -p codesigning | awk '/Developer ID Application/ {print $2; exit}')
[ -n "$IDENTITY" ] || fail "No 'Developer ID Application' certificate found."

swift test
SIGN_IDENTITY="$IDENTITY" SIGN_FLAGS="--options runtime --timestamp" scripts/build.sh

mkdir -p dist
APP="build/Scroll Boost.app"
ZIP="dist/ScrollBoost-$VERSION.zip"
ditto -c -k --keepParent "$APP" "$ZIP"
xcrun notarytool submit "$ZIP" --keychain-profile "$NOTARY_PROFILE" --wait
xcrun stapler staple "$APP"          # fails if Apple rejected the app
rm "$ZIP"
ditto -c -k --keepParent "$APP" "$ZIP"

echo "Done: $ZIP"
