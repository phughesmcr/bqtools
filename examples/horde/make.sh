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
"$work/forge" "$root/examples/forge/castings" "$work/art"
"$work/bqpack" make "$work/horde.wad" "$work/art/wad"
# The map names the WAD, which has to lie beside it.
cp "$root/examples/horde/arena.map" "$work/start.map"
"$work/bqbsp" "$work/start.map"
# A box to pick up is a small level too.
for item in "$root"/examples/horde/b_*.map; do
    cp "$item" "$work/"
    level=$work/$(basename "$item" .map)
    "$work/bqbsp" "$level.map"
    "$work/bqlight" "$level.bsp"
    cp "$level.bsp" "$game/maps/"
done
# `textures` and `gfx` are finer pictures with reliefs, for engines of today.
cp -R "$work/art/progs" "$work/art/sound" "$work/art/textures" "$work/art/gfx" "$game/"
"$work/bqvis" "$work/start.bsp"
# The reliefs need to know where the light comes from, which is in the .lux.
"$work/bqlight" "$work/start.bsp" --extra --lux
cp "$work/start.bsp" "$work/start.lit" "$work/start.lux" "$game/maps/"
echo "made $game, for: bqwindow"
