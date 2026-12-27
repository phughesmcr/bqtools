#!/bin/sh
# Runs one of four parts of the tests, which take about as long as each other, so that four machines can share them. A new
# package is in one of the last two parts without being named here.
#
#     sh .github/tests.sh drawing|levels|programs|games
set -eu

cd "$(dirname "$0")/.."

part_of() {
    case $1 in
    pkg/card | pkg/gles | pkg/light | pkg/render) echo drawing ;;
    bench | examples/forge | examples/mason | pkg/bsp | pkg/mapc | pkg/mapfile | pkg/vis) echo levels ;;
    apps/* | examples/* | vendor/*) echo programs ;;
    pkg/decompile | pkg/progs | pkg/qc | pkg/qcvm | pkg/quakec | pkg/recover) echo programs ;;
    *) echo games ;;
    esac
}

part=$1
set --
for package in bench/package.blood apps/*/package.blood examples/*/package.blood pkg/*/package.blood vendor/*/package.blood; do
    folder=${package%/package.blood}
    if [ "$(part_of "$folder")" = "$part" ]; then set -- "$@" "$folder"; fi
done
if [ $# -eq 0 ]; then
    echo "tests.sh: there's no part $part" >&2
    exit 1
fi
blood test --all-reaching "$@"
