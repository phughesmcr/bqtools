#!/bin/sh
# Runs one or more of the four parts of the tests, which take about as long as each other, so that machines
# can share them.
# A new package is in one of the last two parts without being named here.
# `mac` isn't a fifth part. It's what draws, and what has code that only a Mac compiles.
#
#     sh .github/tests.sh [drawing] [levels] [programs] [games]
#     sh .github/tests.sh mac
set -eu

cd "$(dirname "$0")/.."

part_of() {
    case $1 in
    pkg/gles | pkg/light | pkg/metal | pkg/render) echo drawing ;;
    bench | examples/forge | examples/mason | pkg/bsp | pkg/mapc | pkg/mapfile | pkg/vis) echo levels ;;
    apps/* | examples/* | vendor/*) echo programs ;;
    pkg/b2qc | pkg/bsp2map | pkg/compat | pkg/progs | pkg/qc | pkg/qc2b | pkg/qcc | pkg/qcvm | pkg/quakec | pkg/decompiler) echo programs ;;
    *) echo games ;;
    esac
}

is_for_mac() {
    case $1 in
    apps/bqplay | pkg/gamepad | pkg/input | pkg/dynlib | pkg/midi | pkg/speaker) true ;;
    *) [ "$(part_of "$1")" = drawing ] ;;
    esac
}

parts=" $* "
set --
for package in bench/package.blood apps/*/package.blood examples/*/package.blood pkg/*/package.blood vendor/*/package.blood; do
    folder=${package%/package.blood}
    case $parts in
    " mac ") if is_for_mac "$folder"; then set -- "$@" "$folder"; fi ;;
    *" $(part_of "$folder") "*) set -- "$@" "$folder" ;;
    esac
done
if [ $# -eq 0 ]; then
    echo "tests.sh: there's no part$parts" >&2
    exit 1
fi
blood test --all-reaching "$@"
