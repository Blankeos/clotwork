#!/bin/sh
# Draws the app icon with the app's own shader. Needs rsvg-convert (brew install librsvg).
set -eu
cd "$(dirname "$0")/.."
PATH="$PATH:$HOME/.blood/bin"
blood build --release -o build/clotwork
build/clotwork --icon assets/icon.png
cd assets
set_dir=$(mktemp -d)/Clotwork.iconset
mkdir "$set_dir"
for size in 16 32 128 256 512; do
  rsvg-convert -w "$size" -h "$size" icon.svg -o "$set_dir/icon_${size}x${size}.png"
  rsvg-convert -w $((size * 2)) -h $((size * 2)) icon.svg -o "$set_dir/icon_${size}x${size}@2x.png"
done
iconutil -c icns "$set_dir" -o Clotwork.icns
