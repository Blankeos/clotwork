#!/bin/sh
# Builds build/Clotwork.app. Both the app's version and Blood's come from package.blood.
set -eu
cd "$(dirname "$0")/.."

PATH="$PATH:$HOME/.blood/bin"
command -v blood >/dev/null || { echo "Blood is not installed. See \"Build it yourself\" in the README." >&2; exit 1; }

version=$(sed -n 's/^    version: "\(.*\)"$/\1/p' package.blood)
app=build/Clotwork.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"

# A fresh clone has none of the packages in package.lock yet.
blood pkg fetch
blood build --release -o "$app/Contents/MacOS/clotwork"
cp assets/Clotwork.icns "$app/Contents/Resources/"
cp assets/Info.plist "$app/Contents/"
plutil -replace CFBundleShortVersionString -string "$version" "$app/Contents/Info.plist"
plutil -replace CFBundleVersion -string "$version" "$app/Contents/Info.plist"

# Ad-hoc: seals the bundle, but names no developer.
codesign --force --sign - "$app"
codesign --verify --strict "$app"
echo "$app $version"
