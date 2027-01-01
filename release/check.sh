#!/bin/sh
# Tries what's in dist/ as somebody who has just downloaded it: each archive for this system is unpacked in a new
# folder, its programs start and say their version, a small game compiles and runs, and nothing in there comes from a
# game or names the computer that it was built on.
#
#     sh release/check.sh
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
version=$(sh "$root/release/version.sh")
case $(uname -s) in
Darwin) system=macos ;;
MINGW64_NT-*) system=windows ;;
*) system=linux ;;
esac
# Not everybody has Perl's.
command -v shasum > /dev/null || shasum() { shift 2 && sha256sum "$@"; }
# Git's bash has none, but the tar of Windows knows ZIPs.
command -v unzip > /dev/null || unzip() { "$SYSTEMROOT/System32/tar.exe" -xf "$2" -C "$4"; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

fail() {
    echo "check.sh: $1" >&2
    exit 1
}

has_horde() {
    for file in progs.dat horde.wad maps/start.bsp maps/start.lit maps/start.lux; do
        [ -s "$1/$file" ] || fail "$name has no $file of horde"
    done
}

# What a program says for --version is its name and the version.
says_version() {
    [ "$("$1" --version)" = "$(basename "$1" .exe) $version" ] || fail "$1 --version says something else"
}

# A new Windows doesn't have it, and then no program that wants it starts.
needs_no_vcruntime() {
    if grep -laiF vcruntime "$@"; then fail "$name wants Microsoft's VCRUNTIME140.dll"; fi
}

check_folder() {
    for paper in README.txt LICENSE COPYRIGHT NOTICES.txt; do
        [ -n "$(find "$1" -name $paper -size +0)" ] || fail "$name has no $paper"
    done
    grep -rq --include NOTICES.txt FSD50K "$1" || fail "$name doesn't say whose recordings horde has"
    # Whoever installs it may not be the one who plays.
    private=$(find "$1" ! -perm -044)
    [ -z "$private" ] || fail "$name has what only its owner can read: $private"
    # By their ending: archives, levels, models, pictures, sounds, music and programs of a game. Our own is in `horde`.
    games=$(find "$1" -type f ! -path '*/horde/*' | grep -iE '\.(pak|pk3|kpf|wad|bsp|map|lit|mdl|md[235]|spr|lmp|tga|pcx|wav|ogg|mp3|flac|opus|mid|dat|dem|sav)$' || true)
    [ -z "$games" ] || fail "$name has files of a game: $games"
    # Others built wgpu-native as root, and it names that folder.
    me=/$(id -un)/
    [ "$me" != /root/ ] || me=$HOME
    for secret in "$HOME" "$root" "$me" /Users/ /home/ /private/ /var/folders/; do
        if grep -rlaF -- "$secret" "$1"; then fail "$name names $secret"; fi
        [ $system = windows ] || continue
        # Its own programs write the same folders in another way.
        case $secret in "$HOME" | "$root") secret=$(cygpath -w "$secret") ;; *) secret=$(echo "$secret" | sed 's,/,\\,g') ;; esac
        if grep -rlaF -- "$secret" "$1"; then fail "$name names $secret"; fi
    done
}

cd "$root/dist"
shasum -a 256 -c SHA256SUMS
tried=0
for archive in bqtools-*"$version"*; do
    name=${archive%.zip}
    name=${name%.tar.gz}
    case $name in *"-$system-"* | bqtools-web-*) ;; *) continue ;; esac
    mkdir "$work/$name"
    case $archive in
    *.zip) unzip -q "$archive" -d "$work/$name" ;;
    *)
        # They all belong to root, who may be the one that packs them.
        if [ "$(id -un)" != root ] && tar -tvzf "$archive" | grep -qw "$(id -un)"; then fail "$archive names who packed it"; fi
        tar -xzf "$archive" -C "$work/$name"
        ;;
    esac
    check_folder "$work/$name"
    case $name in
    bqtools-game-*-macos-*)
        codesign --verify --strict "$work/$name/bqtools.app"
        for icon in icon.icns Assets.car; do
            [ -s "$work/$name/bqtools.app/Contents/Resources/$icon" ] || fail "$name has no icon ($icon)"
        done
        says_version "$work/$name/bqtools.app/Contents/MacOS/bqplay"
        has_horde "$work/$name/bqtools.app/Contents/Resources/horde"
        ;;
    bqtools-game-*-windows-*)
        says_version "$work/$name/$name/bqplay.exe"
        needs_no_vcruntime "$work/$name/$name"/*.exe
        has_horde "$work/$name/$name/horde"
        ;;
    bqtools-game-*)
        says_version "$work/$name/bin/bqplay"
        has_horde "$work/$name/share/bqtools/games/horde"
        ;;
    bqtools-cli-*)
        cli=$work/$name/$name
        for program in "$cli"/b*; do says_version "$program"; done
        [ $system != windows ] || needs_no_vcruntime "$cli"/b*
        "$cli/bqcc" "$root/examples/hello/progs.src" -o "$work/hello.dat"
        "$cli/bqcvm" run "$work/hello.dat" main | grep -qx '6 \* 7 = 42' || fail "hello says something else"
        ;;
    bqtools-web-*)
        # Plays a level in Node as the page does. The programs that make it are those of the archive before this.
        [ -n "${cli:-}" ] || fail "to try the page, dist/ also has to have the programs for the command line"
        "$cli/bqcc" "$root"/examples/horde/*.blood -o "$work/horde.dat"
        "$cli/bqbsp" "$root/examples/horde/arena.map" -o "$work/arena.bsp" > "$work/log" 2>&1
        "$cli/bqvis" "$work/arena.bsp" > "$work/log"
        "$cli/bqlight" "$work/arena.bsp" > "$work/log"
        page=$work/$name/$name
        # Everyone who opens the page loads this, on a phone too.
        [ "$(wc -c < "$page/horde/pak0.pk3")" -lt 16000000 ] || fail "$name has 16 MB of horde or more"
        node --no-warnings "$root/apps/bqweb/test.mjs" "$page/bqweb.wasm" "$work/horde.dat" "$work/arena.bsp" "$page/horde/pak0.pk3"
        ;;
    esac
    echo "$archive is fine"
    tried=$((tried + 1))
done
[ $tried -gt 0 ] || fail "dist/ has nothing for this system"
