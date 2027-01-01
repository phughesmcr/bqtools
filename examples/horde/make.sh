#!/bin/sh
# Makes a folder that is a whole game, to play without Quake: the program, the foundry as its first level, which
# ../mason builds, and what the two look and sound like, which ../forge makes. bqplay finds the folder beside itself,
# and offers it to whoever has no Quake. It needs only Blood.
#
#     sh examples/horde/make.sh [FOLDER [light]]
#
# FOLDER is `horde` where it runs, if you name none. With `light`, it's smaller, for a page that has to load it, but
# only our own engine shows all of it.
#
# HORDE_TOOLS can be the full path of a folder with programs that are built already. Those that aren't there get
# built, and stay in it.
set -eu

game=${1:-horde}
weight=${2:-}
root=$(cd "$(dirname "$0")/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

tools=${HORDE_TOOLS:-$work}
for tool in forge mason bqcc bqpack bqbsp bqvis bqlight; do
    [ -x "$tools/$tool" ] || (cd "$root" && blood build $tool.main -o "$tools/$tool")
done

mkdir -p "$game/maps"
"$tools/bqcc" "$root"/examples/horde/*.blood -o "$game/progs.dat"
# What its explosions look like, in engines that know such files.
cp "$root/examples/horde/effectinfo.txt" "$game/"
"$tools/forge" "$root/examples/forge/castings" "$root/examples/forge/recordings" "$work/art" ${weight:+"$weight"}
"$tools/bqpack" make "$work/horde.wad" "$work/art/wad"
# The map names the WAD, which has to lie beside it.
"$tools/mason" "$work/start.map"
"$tools/bqbsp" "$work/start.map"
# A box to pick up is a small level too.
for item in "$root"/examples/horde/b_*.map; do
    cp "$item" "$work/"
    level=$work/$(basename "$item" .map)
    "$tools/bqbsp" "$level.map"
    "$tools/bqlight" "$level.bsp"
    cp "$level.bsp" "$game/maps/"
done
# `textures` and `gfx` are finer pictures with reliefs, for engines of today.
cp -R "$work/art/progs" "$work/art/sound" "$work/art/textures" "$work/art/gfx" "$game/"
"$tools/bqvis" "$work/start.bsp"
# The reliefs need to know where the light comes from, which is in the .lux. The grid lights what moves.
"$tools/bqlight" "$work/start.bsp" --extra --lux --light-grid
cp "$work/start.bsp" "$work/start.lit" "$work/start.lux" "$game/maps/"
# For those who build levels of their own. A page would only take longer to load with it.
[ -n "$weight" ] || cp "$work/horde.wad" "$game/"
echo "made $game, for: bqplay"
