#!/bin/sh
# Builds our maps with ericw-tools, for answers.sh. That one needs Linux, and these tools may run elsewhere.
#
#     ERICW=FOLDER sh pkg/answers/make/levels.sh LEVELS
#
# ERICW has qbsp, vis and light. LEVELS is the folder for what they make. Our own bqbsp and bqpack have to be on the
# PATH, for a WAD with the names of the textures: without one, ericw-tools' light takes water for walls.
set -eu

[ $# -eq 1 ] || { sed -n '2,/^set/s/^#//p' "$0"; exit 2; }
mkdir -p "$1"
levels=$(cd "$1" && pwd)
cd "$(dirname "$0")/../../.."

for map in pkg/answers/level/course.map examples/hop/hop.map examples/horde/arena.map; do
    name=$(basename "$map" .map)
    cp "$map" "$levels/"
    bqbsp "$map" -o "$levels/ours.bsp"
    bqpack make "$levels/$name.wad" "$levels/ours.bsp"
    rm "$levels/ours.bsp"
    for step in "qbsp $name.map" "vis $name.bsp" "light -extra $name.bsp"; do
        (cd "$levels" && "$ERICW"/$step >"$name.log" 2>&1) || { cat "$levels/$name.log"; exit 1; }
    done
done
