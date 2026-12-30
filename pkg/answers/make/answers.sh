#!/bin/sh
# Asks FTEQW for all the answers again, about programs that fteqcc compiled and levels from levels.sh.
#
#     FTEQCC=PROGRAM FTEQW=PROGRAM sh pkg/answers/make/answers.sh LEVELS
#
# FTEQW is the dedicated server, fteqw-sv. It listens on this machine alone, at port $PORT or 27701. Our own bqserver
# has to be on the PATH, for the brightness. This needs Python 3, and takes about three minutes.
set -eu

[ $# -eq 1 ] || { sed -n '2,/^set/s/^#//p' "$0"; exit 2; }
levels=$(cd "$1" && pwd)
port=${PORT:-27701}
cd "$(dirname "$0")/.."
work=$(mktemp -d "$levels/work.XXXXXX")
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/game/id1/maps" "$work/home"
# By this file FTEQW knows the folder of a game.
echo '// ours' >"$work/game/id1/quake.rc"

compile() {
    { echo "$work/progs.dat"; printf '%s\n' "$PWD"/game/defs.qc "$PWD"/game/show.qc "$PWD"/game/player.qc \
        "$PWD/$1" "$PWD"/game/server.qc; } >"$work/progs.src"
    rm -f "$work/progs.dat"
    (cd "$work" && "$FTEQCC" -srcfile progs.src) >"$work/log" 2>&1 || { cat "$work/log"; exit 1; }
    [ -f "$work/progs.dat" ] || { cat "$work/log"; exit 1; }
}

# serve LEVEL [SETTINGS..]: runs the program until it's done. What it said is in $work/log then.
serve() {
    cp "$work/progs.dat" "$work/game/id1/"
    cp "$levels/$1.bsp" "$work/game/id1/maps/"
    level=$1
    shift
    (cd "$work" && HOME="$work/home" timeout 90 "$FTEQW" -nohome -basedir "$work/game" +set sv_public 0 \
        +set sv_port "127.0.0.1:$port" +set sv_listen_qw 0 +set sv_listen_nq 1 +set sv_progs progs.dat \
        +set maxclients 4 "$@" +map "$level" >"$work/log" 2>&1 </dev/null) || true
    grep -q '^END' "$work/log" || { cat "$work/log"; exit 1; }
}

answers() { sed -n '/^ANSWERS$/,/^END$/p' "$work/log" | sed '1d;$d' | grep -v '^New client connected$'; }

# ask PROGRAM LEVEL ANSWERS [SETTINGS..]
ask() {
    program=$1 level=$2 text=$3
    shift 3
    compile "$program"
    serve "$level" "$@"
    answers >"$text"
    echo "$text: $(wc -l <"$text") lines"
}

ask quakec/corners.qc course quakec/corners.txt
ask quakec/whole.qc course quakec/whole.txt
ask level/level.qc course level/course.txt
ask level/around.qc hop level/hop.txt
ask level/around.qc arena level/arena.txt

# FTEQW's server knows nothing of light, so ours reads what ericw-tools' light wrote.
compile level/brightness.qc
echo '9 quit' >"$work/script.txt"
bqserver play "$work/progs.dat" "$levels/course.bsp" "$work/script.txt" >"$work/log" 2>/dev/null
answers >level/brightness.txt

# A client that says "forward" is all the player needs. A frame always takes as long as the last.
{ sleep 1; python3 make/listen.py "$port"; } &
ask moves/moves.qc course moves/moves.txt +set sv_mintic 0.015625 +set sv_maxtic 0.015625 +set sv_limittics 100
wait
# QuakeWorld's physics, without the network's rounding of places.
ask moves/steps.qc course moves/steps.txt +set sv_nqplayerphysics 0 +set sv_bigcoords 1

compile wire/wire.qc
{ sleep 1; python3 make/listen.py "$port" wire/nq.wire; } &
{ sleep 1; python3 make/listen_qw.py "$port" wire/qw.wire; } &
serve course +set sv_mintic 0.05 +set sv_maxtic 0.05 +set sv_limittics 100 +set sv_demofps 20 +set deathmatch 1 \
    +set sv_listen_qw 1 +set sv_mapcheck 0
wait
grep -E '^([0-9]+|heard): ' "$work/log" >wire/wire.txt
cp "$(find "$work/game" -name 'game.mvd')" wire/game.wire
ls -l wire/*.wire
