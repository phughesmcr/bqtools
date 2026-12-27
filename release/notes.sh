#!/bin/sh
# Prints what CHANGELOG.md says about our version, which is also the text of its page on GitHub.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
version=$(sh "$root/release/version.sh")
notes=$(awk -v version="$version" '/^## / { on = $2 == version; next } on' "$root/CHANGELOG.md")
if [ -z "$notes" ]; then
    echo "notes.sh: CHANGELOG.md says nothing about $version" >&2
    exit 1
fi
printf '%s\n' "$notes"
