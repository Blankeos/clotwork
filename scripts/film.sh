#!/bin/sh
# Records build/film/clotwork.mp4, and redraws the README's pictures in assets/. Needs ffmpeg and about 4 GB free.
# Nothing is captured from the screen: the app draws every frame itself.
set -eu
cd "$(dirname "$0")/.."
app="$PWD/build/Clotwork.app/Contents/MacOS/clotwork"
frames=$(mktemp -d)
trap 'rm -r "$frames"' EXIT
mkdir -p build/film

"$app" --film "$frames"
ffmpeg -v error -y -framerate 60 -i "$frames/%05d.png" -i "$frames/sound.wav" \
  -c:v libx264 -crf 17 -preset veryfast -pix_fmt yuv420p -c:a aac -b:a 160k -movflags +faststart \
  build/film/clotwork.mp4

# The moving picture: a pull on the pool, the last seconds and the flood, then the break.
ffmpeg -v error -y -i build/film/clotwork.mp4 \
  -vf "select='between(n,620,790)+between(n,1420,1640)+between(n,2050,2200)',setpts=N/60/TB,fps=16.67,scale=330:-2:flags=lanczos,split[a][b];[a]palettegen=max_colors=160:stats_mode=full[p];[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle" \
  -an assets/clotwork.gif

"$app" --shots "$frames"
i=0
for name in focus halfway flood break settings; do
  ffmpeg -v error -y -i "$frames/shot-$i.png" -q:v 3 "assets/$name.jpg"
  i=$((i + 1))
done
ls -l build/film/clotwork.mp4 assets
