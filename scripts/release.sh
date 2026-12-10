#!/bin/sh
# Erstellt eine veröffentlichungsfähige Version: signiert, von Apple notarisiert,
# als ZIP gepackt, samt Homebrew-Cask. Veröffentlicht selbst nichts.
# Voraussetzungen: siehe docs/RELEASING.md
set -eu
cd "$(dirname "$0")/.."

PLIST=Resources/Info.plist
RELEASE_REPO=${RELEASE_REPO:-LarsDD0815/scroll-boost-releases}
NOTARY_PROFILE=${NOTARY_PROFILE:-scrollboost}
VERSION=$(plutil -extract CFBundleShortVersionString raw "$PLIST")

fail() { echo "Abbruch: $1" >&2; exit 1; }

[ -n "$(plutil -extract SBDonateURL raw "$PLIST")" ] || fail "SBDonateURL in $PLIST ist leer."
grep -q "ENTWURF" Resources/Lizenz.txt && fail "Resources/Lizenz.txt ist noch als ENTWURF markiert."
IDENTITY=$(security find-identity -v -p codesigning | awk '/Developer ID Application/ {print $2; exit}')
[ -n "$IDENTITY" ] || fail "Kein 'Developer ID Application'-Zertifikat gefunden."

swift test
SIGN_IDENTITY="$IDENTITY" SIGN_FLAGS="--options runtime --timestamp" scripts/build.sh

mkdir -p dist
APP="build/Scroll Boost.app"
ZIP="dist/ScrollBoost-$VERSION.zip"
ditto -c -k --keepParent "$APP" "$ZIP"
xcrun notarytool submit "$ZIP" --keychain-profile "$NOTARY_PROFILE" --wait
xcrun stapler staple "$APP"          # schlägt fehl, falls Apple abgelehnt hat
rm "$ZIP"
ditto -c -k --keepParent "$APP" "$ZIP"

SHA=$(shasum -a 256 "$ZIP" | awk '{print $1}')
sed -e "s|@VERSION@|$VERSION|" -e "s|@SHA256@|$SHA|" -e "s|@REPO@|$RELEASE_REPO|g" \
    packaging/scroll-boost.rb.template > dist/scroll-boost.rb

echo "Fertig: $ZIP und dist/scroll-boost.rb"
