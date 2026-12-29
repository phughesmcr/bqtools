#!/bin/sh
# Makes all that the trailer shows beside its games: what our programs print, the pictures of the web page, and the
# foundry of Horde as each tool leaves it. WORK/games has to have links to the games, as trailer/README.md says.
# Needs Python 3, Node.js, ffmpeg, curl, and a Chrome. It fetches the recordings that the music is played with, about
# 770 MB.
#
#     sh trailer/prepare.sh WORK CHROME
#
# CHROME is the program itself. Nothing of this opens a window. The server is at 127.0.0.1.
set -eu
[ $# -eq 2 ] || { sed -n '2,10p' "$0"; exit 1; }
mkdir -p "$1"
work=$(cd "$1" && pwd) chrome=$2
root=$(cd "$(dirname "$0")/.." && pwd)
quake=$work/games/quake
bin=$work/bin
cd "$root"
mkdir -p "$bin" "$work/casts" "$work/code" "$work/reels" "$work/saves"
for tool in forge mason bqcc bqcvm bqagent bqserver bqpack bqbsp bqvis bqlight; do
    blood build $tool.main -o "$bin/$tool"
done

echo "The instruments"
# Each from the address in the list, and only if it's the file that the list means.
mkdir -p "$work/instruments"
grep -v '^#' trailer/instruments.txt | while read -r _ _ _ sum from; do
    name=$(echo "$sum" | cut -c 1-16)
    [ -f "$work/instruments/$name.wav" ] || echo "$sum $from $name"
done | (cd "$work/instruments" && xargs -P 8 -L 1 sh -c '
    curl --silent --show-error --fail --location --proto "=https" --retry 3 --output "$2.part" "$1" &&
        echo "$0  $2.part" | shasum -a 256 -c - > "$2.log" &&
        ffmpeg -nostdin -loglevel error -y -i "$2.part" -t 20 -c:a pcm_f32le "$2.new.wav" &&
        mv "$2.new.wav" "$2.wav" && rm "$2.part" "$2.log" || { echo "cannot use $1" >&2; exit 255; }')

echo "Quake's own program, back to code"
rm -rf "$work/quake"
(cd "$work" && ln -sf "$quake/id1/pak0.pak" pak0.pak &&
    python3 "$root/trailer/record.py" casts/decompile.cast 100 30 10 -- "$bin/bqcvm" decompile pak0.pak -o quake)
cp "$work"/quake/*.qc "$work/code/"
(cd "$work/quake" && python3 "$root/trailer/typist.py" "$work/casts/mistake.txt" "$bin/bqcc" weapons.qc 225 \
    'self.currentammo = self.ammo_shels - \b\b\b\b\blls - 1;')

echo "One source, run in three ways"
blood build hello.main -o "$bin/hello"
blood build hello.main --target wasm32-wasip1 -o "$bin/hello.wasm"
"$bin/bqcc" examples/hello/hello.blood -o "$work/hello.dat"
python3 trailer/record.py "$work/casts/native.cast" 60 10 20 -- "$bin/hello"
python3 trailer/record.py "$work/casts/wasm.cast" 60 10 20 -- node --no-warnings examples/wasi.mjs "$bin/hello.wasm"
python3 trailer/record.py "$work/casts/vm.cast" 60 10 20 -- "$bin/bqcvm" run "$work/hello.dat" play

echo "A level, by lines of text"
# As the film shows the command: the game's folder is where it runs, and what it saves stays there too.
mkdir -p "$work/play"
ln -sf "$bin/bqagent" "$work/play/bqagent"
ln -sfn "$quake/id1" "$work/play/id1"
(cd "$work/play" && HOME="$work/play" python3 "$root/trailer/record.py" "$work/casts/e1m1.cast" 120 38 4 \
    '0.3=step 236 +forward\n' '0.45=turn -102\n' '0.6=go 100 +forward\n' '0.75=go 300\n' '0.9=face #88\n' \
    '1.0=go 72 +attack\n' '1.15=map\n' -- ./bqagent e1m1)

echo "A server, and three who join it"
python3 trailer/record.py "$work/casts/server.cast" 100 30 24 -- "$bin/bqserver" serve --deathmatch \
    --address 127.0.0.1:26011 --name bqtools "$quake/id1/pak1.pak:maps/dm6.bsp" &
sleep 2.5
for name in ranger bitterman corvus; do
    python3 trailer/record.py "$work/$name.cast" 80 24 9 -- "$bin/bqagent" --with-others \
        --basedir "$quake" --saves "$work/saves" --command "name $name" --command "connect 127.0.0.1:26011" &
    sleep 1.5
done
wait

echo "The web page, in a window and on a phone"
(cd "$work" && sh "$root/apps/bqweb/page.sh")
take_reel() {
    rm -rf "$work/pictures" "$work/reels/$1"
    mkdir -p "$work/reels/$1"
    node trailer/browser.mjs "$chrome" "$work/bqweb-page" "$quake/id1" "$work/pictures" "$2" $3
    ffmpeg -loglevel error -y -start_number 0 -i "$work/pictures/%04d.png" -pix_fmt rgb24 -start_number 1 \
        "$work/reels/$1/%04d.ppm"
    [ ! -f "$work/pictures/thumb.txt" ] || cp "$work/pictures/thumb.txt" "$work/reels/$1/"
}
take_reel desk 2.2 ""
take_reel phone 1.8 phone

echo "Horde, and its level as each tool leaves it"
rm -rf "$work/horde" "$work/growth"
sh examples/horde/make.sh "$work/horde"
growth=$work/growth
mkdir -p "$growth"
"$bin/mason" "$growth/start.map"
"$bin/forge" examples/forge/castings examples/forge/recordings "$work/art"
for state in clay flat direct bounce; do
    mkdir -p "$growth/$state"
    for part in maps progs sound gfx progs.dat; do cp -R "$work/horde/$part" "$growth/$state/"; done
done
cp -R "$work/horde" "$growth/full"
rm "$growth/flat/maps/start.lit" "$growth/flat/maps/start.lux" "$growth/bounce/maps/start.lux"
# Without paint, in even light.
python3 trailer/clay.py "$growth/start.map" "$growth/clay/maps/start.map"
"$bin/bqpack" make "$growth/clay/maps/horde.wad" "$work/art/wad"
(cd "$growth/clay/maps" && "$bin/bqbsp" start.map && "$bin/bqvis" start.bsp &&
    "$bin/bqlight" start.bsp --extra4 --lux --light-grid)
# The lamps alone, before their light comes back from the walls.
"$bin/bqlight" "$growth/direct/maps/start.bsp" --extra --lux --light-grid \
    --world _bounce=0 --world _minlight=0 --world _sunlight2=0
echo "ready: sh trailer/make.sh $1 1080 OUT.mp4"
