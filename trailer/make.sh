#!/bin/sh
# Makes the trailer: films all cuts, several at once, mixes the sound, and joins them. trailer/README.md says what has
# to be in WORK. Needs ffmpeg.
#
#     sh trailer/make.sh WORK HEIGHT OUT.mp4 [HOW MANY AT ONCE] [FIRST CUT] [LAST CUT]
#
# With a first and a last cut, only those are filmed again, and the others are taken as they are.
set -eu
[ $# -ge 3 ] || { sed -n '2,8p' "$0"; exit 1; }
work=$1 height=$2 out=$3 jobs=${4:-5}
mkdir -p "$work/cuts"
film="$work/film"
blood build film.main -o "$film"
last=$(($("$film" count) - 1))

film_one() {
    size=$((height * 16 / 9))x$height
    "$film" cut "$work" "$height" "$1" 2> "$work/cuts/$1.log" |
        ffmpeg -loglevel error -y -f rawvideo -pix_fmt rgb24 -s "$size" -r 60 -i - \
            -c:v libx264rgb -qp 0 -preset ultrafast "$work/cuts/$1.mkv"
}

running=0
for n in $(seq "${5:-0}" "${6:-$last}"); do
    film_one "$n" &
    running=$((running + 1))
    [ $((running % jobs)) -ne 0 ] || wait
done
wait

: > "$work/cuts/list.txt"
for n in $(seq 0 "$last"); do echo "file '$n.mkv'" >> "$work/cuts/list.txt"; done
"$film" mix "$work" "$work/sound.wav"
ffmpeg -loglevel error -y -f concat -safe 0 -i "$work/cuts/list.txt" -i "$work/sound.wav" \
    -vf "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p" -colorspace bt709 -color_primaries bt709 \
    -color_trc bt709 -c:v libx264 -preset slow -crf 16 -c:a aac -b:a 256k -shortest -movflags +faststart "$out"
