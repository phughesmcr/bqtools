#!/bin/sh
# Makes a folder with a page that plays Quake: bqweb-page, in the folder that it runs in. Our own game, Horde, goes in as
# examples/horde/make.sh makes it. With the folder of a LibreQuake, the one that has id1 in it, that game does too, with its
# licences.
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

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
# Its programs stay there, as bqpack is needed here too.
export HORDE_TOOLS="${HORDE_TOOLS:-$work}"
sh "$root/examples/horde/make.sh" "$work/horde" light

mkdir -p "$page/horde"
# One small file loads faster than a hundred.
"$HORDE_TOOLS/bqpack" make "$page/horde/pak0.pk3" "$work/horde"
# A fifth smaller this way, and nearly as fast wherever a graphics card draws.
(cd "$root" && blood build bqweb --emit cdylib --target wasm32-unknown-unknown --opt s --lto full -o "$page/bqweb.wasm")
cp "$root/apps/bqweb/index.html" "$root/apps/bqweb/bqweb.js" "$root/apps/bqweb/card.js" "$root/apps/bqweb/touch.js" "$page/"
cp "$root/assets/bqtools.svg" "$root/assets/icon.svg" "$root/assets/page.jpg" "$page/"
# A film for behind the page's first words, if there is one.
if [ -f "$root/assets/page.mp4" ]; then cp "$root/assets/page.mp4" "$page/film.mp4"; fi
sh "$root/release/papers.sh" "$page"
cp "$root/examples/forge/recordings/CREDITS.md" "$page/sounds.txt"

if [ -n "$free" ]; then
    mkdir -p "$page/id1"
    cp "$free/id1/pak0.pak" "$free/id1/pak1.pak" "$page/id1/"
    cp -R "$free/id1/docs" "$page/id1/"
    if [ -d "$free/id1/music" ]; then cp -R "$free/id1/music" "$page/id1/"; fi
fi
echo "made $page, for: python3 -m http.server --bind 127.0.0.1 --directory $page"
