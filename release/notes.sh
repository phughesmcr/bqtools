#!/bin/sh
# Prints what CHANGELOG.md says about our version, which is also the text of its page on GitHub. It fails while that
# still says that the version isn't released, so that no page says it.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
version=$(sh "$root/release/version.sh")
# The empty lines under the header are left out.
notes=$(awk -v version="$version" '/^## / { on = $2 == version; next } on && (NF || said) { said = 1; print }' \
    "$root/CHANGELOG.md")
if [ -z "$notes" ]; then
    echo "notes.sh: CHANGELOG.md says nothing about $version" >&2
    exit 1
fi
if printf '%s\n' "$notes" | grep -qx 'Not released yet\.'; then
    echo "notes.sh: CHANGELOG.md still says that $version isn't released. Take that line out first" >&2
    exit 1
fi
printf '%s\n' "$notes"
