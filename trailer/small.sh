#!/bin/sh
# Makes a film small enough for Discord and GitHub, where files up to 10 MB are free: 720 lines, in two passes.
#
#     sh trailer/small.sh FILM.mp4 OUT.mp4 [PICTURES A SECOND] [MEGABYTES]
set -eu
[ $# -ge 2 ] || { sed -n '2,4p' "$0"; exit 1; }
film=$1 out=$2 rate=${3:-60} size=${4:-9.3}
log=$(mktemp -d)
trap 'rm -rf "$log"' EXIT
seconds=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$film")
# In thousands of bits a second. The sound has 128 of them, and the file itself takes a little.
bits=$(echo "$size * 8000 / $seconds - 132" | bc)
for pass in 1 2; do
    ffmpeg -loglevel error -y -i "$film" -vf "fps=$rate,scale=1280:720:flags=lanczos" -c:v libx264 -profile:v high \
        -pix_fmt yuv420p -preset veryslow -b:v "${bits}k" -pass "$pass" -passlogfile "$log/pass" \
        -x264-params aq-mode=3:aq-strength=0.9 -c:a aac -b:a 128k -movflags +faststart "$out"
done
ls -l "$out"
