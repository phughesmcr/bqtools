#!/bin/sh
# Runs one or more of the five parts of the tests, so that machines can share them. Each took 4 to 8 minutes on GitHub's
# with Linux, in January 2027.
# A new package is in `programs` or `rest` without being named here.
# `mac` isn't a sixth part. It's what draws, and what has code that only a Mac compiles.
#
#     sh .github/tests.sh [levels] [language] [programs] [play] [rest]
#     sh .github/tests.sh mac
set -eu

cd "$(dirname "$0")/.."

part_of() {
    case $1 in
    bench | examples/forge | examples/mason | pkg/bsp | pkg/light | pkg/mapc | pkg/mapfile | pkg/vis) echo levels ;;
    pkg/gles | pkg/metal | pkg/render) echo levels ;;
    pkg/b2qc | pkg/bsp2map | pkg/classes | pkg/compat | pkg/decompiler | pkg/progs | pkg/qc | pkg/qc2b | pkg/qcc | pkg/qcvm | pkg/quakec) echo language ;;
    apps/* | examples/* | vendor/*) echo programs ;;
    pkg/play | pkg/qcserver) echo play ;;
    *) echo rest ;;
    esac
}

is_for_mac() {
    case $1 in
    apps/bqplay | pkg/gamepad | pkg/input | pkg/dynlib | pkg/midi | pkg/speaker) true ;;
    pkg/gles | pkg/metal | pkg/render) true ;;
    *) false ;;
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
