#!/bin/sh
# Makes a folder with a page that plays Quake: bqweb-page, in the folder that it runs in. With the folder of a LibreQuake, the
# one that has id1 in it, that game goes in as well, with its licences.
#
#     sh apps/bqweb/page.sh [LIBREQUAKE]
set -eu

here=$PWD
root=$(cd "$(dirname "$0")/../.." && pwd)
page=$here/bqweb-page
free=${1:-}
if [ -n "$free" ] && ! [ -f "$free/id1/docs/COPYING" ]; then
    echo "page.sh: $free has no LibreQuake in it, with its licence in id1/docs/COPYING" >&2
    exit 1
fi

mkdir -p "$page"
# With a script for Clang, such as bqwindow's, Blood 0.0.23 makes a module that fails.
unset BLOOD_CC
(cd "$root" && blood build bqweb --emit cdylib --target wasm32-unknown-unknown -o "$page/bqweb.wasm")
cp "$root/apps/bqweb/index.html" "$root/apps/bqweb/bqweb.js" "$root/apps/bqweb/card.js" "$root/LICENSE" "$page/"
cat "$root/COPYRIGHT" "$root"/vendor/*/LICENSE > "$page/COPYRIGHT"

if [ -n "$free" ]; then
    mkdir -p "$page/id1"
    cp "$free/id1/pak0.pak" "$free/id1/pak1.pak" "$page/id1/"
    cp -R "$free/id1/docs" "$page/id1/"
    if [ -d "$free/id1/music" ]; then cp -R "$free/id1/music" "$page/id1/"; fi
fi
echo "made $page, for: python3 -m http.server --bind 127.0.0.1 --directory $page"
