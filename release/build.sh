#!/bin/sh
# Builds what a release has for this system into dist/, which git ignores: the game, the programs for the command
# line, and the page. Without words it builds all three.
#
#     sh release/build.sh [game] [cli] [web]
#
# `game` takes what docs/building.md lists, and `web` takes wasm-ld and zip. Then `sh release/check.sh` tries what
# came out. SHA256SUMS lists all that's in dist/, so it builds nothing while archives of another version are there.
# `LTO=off` builds the game and the programs in less than half the time. They're slower then, so it's only
# for tests.
#
# On Windows it runs in Git's bash, and makes no page.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
version=$(sh "$root/release/version.sh")
dist=$root/dist
case $(uname -s)-$(uname -m) in
Darwin-arm64) system=macos-arm64 ;;
Linux-x86_64) system=linux-x86_64 ;;
Linux-aarch64) system=linux-arm64 ;;
MINGW64_NT-*-x86_64) system=windows-x86_64 ;;
*) echo "build.sh: Blood makes no programs for $(uname -sm)" >&2 && exit 1 ;;
esac

if [ "$system" = windows-x86_64 ]; then
    # Blood's programs want VCRUNTIME140.dll, which a new Windows doesn't have. The linker reads this before its own
    # words, so what's in that library goes into the programs. The rest of C's library is part of Windows.
    export LINK="libcmt.lib libvcruntime.lib -nodefaultlib:libucrt.lib"
    [ $# -gt 0 ] || set -- cli game
fi
# Here the programs run as fast with either kind, and `thin` builds sooner. Nobody has timed it on ARM, where `full` can
# halve what a picture takes.
case $system in *-x86_64) lto=thin ;; *) lto=full ;; esac
export LTO="${LTO:-$lto}"

[ $# -gt 0 ] || set -- cli game web
for part in "$@"; do
    case $part in
    game | cli | web) ;;
    *) echo "build.sh: there's no $part, only game, cli and web" >&2 && exit 1 ;;
    esac
done
for old in "$dist"/bqtools-*; do
    [ -e "$old" ] || continue
    case ${old##*/} in
    bqtools-game-"$version"-* | bqtools-cli-"$version"-* | bqtools-web-"$version".zip) ;;
    *) echo "build.sh: dist/ has ${old##*/}, which isn't of $version. Move it away first" >&2 && exit 1 ;;
    esac
done
# Not everybody has Perl's.
command -v shasum > /dev/null || shasum() { shift 2 && sha256sum "$@"; }

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
# The game and the page both have horde in them. This is where examples/horde/make.sh finds and leaves what makes it.
export HORDE_TOOLS="$work/tools"
mkdir -p "$dist" "$HORDE_TOOLS"

# Git's bash has no zip, but the tar of Windows makes one.
pack_for_windows() {
    rm -f "$dist/$1.zip"
    (cd "$work" && "$SYSTEMROOT/System32/tar.exe" -a -cf "$1.zip" "$1")
    mv "$work/$1.zip" "$dist/"
}

build_game() {
    (cd "$work" && sh "$root/apps/bqplay/app.sh")
    case $system in
    macos-arm64)
        # `ditto` packs an app so that its signature survives.
        ditto -c -k --norsrc --keepParent "$work/bqtools.app" "$dist/bqtools-game-$version-$system.zip"
        ;;
    windows-x86_64) pack_for_windows "bqtools-game-$version-$system" ;;
    *) mv "$work/bqtools-game-$version-$system.tar.gz" "$dist/" ;;
    esac
}

build_cli() {
    name=bqtools-cli-$version-$system
    ending=
    [ "$system" != windows-x86_64 ] || ending=.exe
    mkdir "$work/$name"
    for app in bqagent bqbsp bqcc bqcvm bqlevel bqlight bqpack bqserver bqvis; do
        (cd "$root" && blood build $app.main --lto "$LTO" -o "$work/$name/$app$ending")
    done
    cp "$work/$name"/b* "$HORDE_TOOLS/"
    if [ "$system" = windows-x86_64 ]; then
        sh "$root/release/papers.sh" "$work/$name" cli-windows
        pack_for_windows "$name"
        return
    fi
    sh "$root/release/papers.sh" "$work/$name"
    sh "$root/release/tar.sh" "$dist/$name.tar.gz" "$work" "$name"
}

build_web() {
    name=bqtools-web-$version
    (cd "$work" && sh "$root/apps/bqweb/page.sh")
    mv "$work/bqweb-page" "$work/$name"
    rm -f "$dist/$name.zip"
    (cd "$work" && zip -q -r -X "$dist/$name.zip" "$name")
}

(cd "$root" && blood pkg fetch > "$work/log") || { cat "$work/log" >&2; exit 1; }
# The programs for the command line come first, as they make horde for the other two.
case " $* " in *" cli "*) build_cli ;; esac
for part in "$@"; do
    if [ "$part" != cli ]; then "build_$part"; fi
done

cd "$dist"
shasum -a 256 bqtools-* > SHA256SUMS
ls -l bqtools-*
