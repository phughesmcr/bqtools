#!/bin/sh
# Makes a folder with all of the game: its two programs, its room, its font and its sounds. It needs only Blood.
#
#     sh examples/echo/make.sh [FOLDER]
#
# FOLDER is `echo` where it runs, if you name none. ECHO_TOOLS can be the full path of a folder with bqcc and bqbsp, if
# you have built or downloaded them already.
set -eu

game=${1:-echo}
root=$(cd "$(dirname "$0")/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

tools=${ECHO_TOOLS:-$work}
for tool in bqcc bqbsp; do
    [ -x "$tools/$tool" ] || (cd "$root" && blood build $tool.main -o "$tools/$tool")
done
(cd "$root" && blood build echo.main -o "$work/echo")

mkdir -p "$game/maps"
"$tools/bqcc" "$root/examples/echo/server.qc" -o "$game/progs.dat"
"$tools/bqcc" "$root/examples/echo/client.qc" -o "$game/csprogs.dat"
"$tools/bqbsp" "$root/examples/echo/room.map" -o "$game/maps/start.bsp"
"$work/echo" "$game"
echo "made $game, for: bqplay $game/maps/start.bsp"
