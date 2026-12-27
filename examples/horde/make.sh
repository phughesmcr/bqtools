#!/bin/sh
# Makes a folder that is a whole game, to play without Quake: the program, the arena as its first level, and what the two
# look like, which ../forge draws. bqwindow finds the folder beside itself, and offers it to whoever has no Quake. It needs
# only Blood.
#
#     sh examples/horde/make.sh [FOLDER]
#
# FOLDER is `horde` where it runs, if you name none.
set -eu

game=${1:-horde}
root=$(cd "$(dirname "$0")/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

for tool in forge bqcc bqpack bqbsp bqvis bqlight; do
    (cd "$root" && blood build $tool.main -o "$work/$tool")
done

mkdir -p "$game/maps"
"$work/bqcc" "$root"/examples/horde/*.blood -o "$game/progs.dat"
"$work/forge" "$work/art"
"$work/bqpack" make "$work/horde.wad" "$work/art/textures"
# The map names the WAD, which has to lie beside it.
cp "$root/examples/horde/arena.map" "$work/start.map"
"$work/bqbsp" "$work/start.map"
"$work/bqvis" "$work/start.bsp"
"$work/bqlight" "$work/start.bsp" --extra
cp "$work/start.bsp" "$work/start.lit" "$game/maps/"
echo "made $game, for: bqwindow"
