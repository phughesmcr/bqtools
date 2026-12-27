#!/bin/sh
# Makes a folder that is a whole game, to play without Quake: the program, and the arena as its first level. bqwindow finds
# it beside itself, and offers it to whoever has no Quake. It needs only Blood.
#
#     sh examples/horde/make.sh [FOLDER]
#
# FOLDER is `horde` where it runs, if you name none.
set -eu

game=${1:-horde}
root=$(cd "$(dirname "$0")/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

for tool in bqcc bqbsp bqvis bqlight; do
    (cd "$root" && blood build $tool.main -o "$work/$tool")
done

mkdir -p "$game/maps"
"$work/bqcc" "$root"/examples/horde/*.blood -o "$game/progs.dat"
"$work/bqbsp" "$root/examples/horde/arena.map" -o "$work/start.bsp"
"$work/bqvis" "$work/start.bsp"
"$work/bqlight" "$work/start.bsp" --extra
cp "$work/start.bsp" "$work/start.lit" "$game/maps/"
echo "made $game, for: bqwindow"
