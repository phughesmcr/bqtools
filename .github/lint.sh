#!/bin/sh
# Fails if `blood lint` has anything to say, also if it's only advice. What's in vendor/ stays as its authors wrote it.
#
#     sh .github/lint.sh
set -eu

cd "$(dirname "$0")/.."
status=0
said=$(blood lint) || status=$?
ours=$(printf '%s\n' "$said" | grep -v '^vendor/' || true)
if [ $status != 0 ] || printf '%s\n' "$ours" | grep -qE '^[^ ]+\.blood:[0-9]+'; then
    printf '%s\n' "$ours" >&2
    exit 1
fi
