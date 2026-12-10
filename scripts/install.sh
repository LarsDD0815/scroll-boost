#!/bin/sh
# Builds the app, installs it into ~/Applications and restarts it.
set -eu
cd "$(dirname "$0")/.."

scripts/build.sh
pkill -x ScrollBoost || true
sleep 1
mkdir -p "$HOME/Applications"
rm -rf "$HOME/Applications/Scroll Boost.app"
cp -R "build/Scroll Boost.app" "$HOME/Applications/"
open "$HOME/Applications/Scroll Boost.app"
