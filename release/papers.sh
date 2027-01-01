#!/bin/sh
# Puts into a folder what comes along with our programs: README.txt says what this is and where its source is, LICENSE
# and COPYRIGHT are ours, and NOTICES.txt has those of everything that's linked in. `game-linux` is for bqplay on
# Linux, which has more in it, and the other two are for Windows, where we're new.
#
#     sh release/papers.sh FOLDER [game-linux | game-windows | cli-windows]
set -eu

to=$1
kind=${2:-}
root=$(cd "$(dirname "$0")/.." && pwd)
version=$(sh "$root/release/version.sh")
home=https://github.com/phughesmcr/bqtools

# Blood brings its own with each version.
pin=$(sed -n 's/^ *toolchain: "\(.*\)".*/\1/p' "$root/workspace.blood")
blood=$HOME/.blood/toolchains/v$pin
[ -f "$blood/THIRD-PARTY-NOTICES.md" ] || blood=$(dirname "$(readlink -f "$(command -v blood)")")
# On Windows the program has a folder of its own in there.
[ -f "$blood/THIRD-PARTY-NOTICES.md" ] || blood=$(dirname "$blood")
if ! [ -f "$blood/THIRD-PARTY-NOTICES.md" ]; then
    echo "papers.sh: Blood $pin isn't installed with its THIRD-PARTY-NOTICES.md" >&2
    exit 1
fi

cp "$root/LICENSE" "$root/COPYRIGHT" "$to/"

part() { printf '\n%s\n%s\n\n' "$(printf '%100s' '' | tr ' ' =)" "$1"; }
{
    echo "What others wrote in the programs of bqtools $version or recorded for its game, and their licences."
    part "korotkoff's decoders for music: https://github.com/sithtoast/korotkoff"
    cat "$root/vendor/korotkoff/LICENSE"
    part "The reference decoder for Opus in RFC 6716, which the one of korotkoff follows"
    cat "$root/vendor/korotkoff/LICENSE-OPUS"
    part "The recordings that the sounds of Horde are mixed from"
    cat "$root/examples/forge/recordings/CREDITS.md"
    part "Blood $pin: https://github.com/anomalyco/blood"
    cat "$blood/LICENSE"
    part "What Blood has from others. Some of it is only in Blood itself, and not in these programs."
    cat "$blood/THIRD-PARTY-NOTICES.md"
    part "Unicode's data, which Blood has tables of"
    cat "$blood/UNICODE-LICENSE.txt"
    if [ "$kind" = game-linux ]; then
        part "wgpu-native: https://github.com/gfx-rs/wgpu-native"
        cat "$root/release/wgpu-native.txt"
    fi
} > "$to/NOTICES.txt"

{
    cat << END
bqtools $version

Tools for making Quake mods and levels, and an engine to play them in, written in Blood.
Quake itself doesn't come with it.

How to use it:    $home/blob/v$version/docs/README.md
What's new:       $home/blob/v$version/CHANGELOG.md
Its source:       $home/tree/v$version

It's free software under the GNU General Public License, version 2 or later, without any
warranty. LICENSE has version 2, COPYRIGHT says whose work it is, and NOTICES.txt has the
licences of what's linked in.
END
    if [ "$kind" = game-linux ]; then
        cp "$root/release/GPL-3.txt" "$to/"
        cat << END

This program as a whole is under version 3 of that licence, which is in GPL-3.txt, because
two parts of wgpu-native are under the Apache licence, and that doesn't fit version 2.
END
    fi
    if [ "$kind" = game-windows ]; then
        cat << END

Open bqplay.exe to play. It finds Quake where Steam, GOG and Epic put it, and without Quake
there's a game of our own, Horde. Keep the folder horde beside it.

On Windows the game is experimental. What it doesn't do there yet:

  It draws with the processor, and not with the graphics card.
  It plays no MIDI music, which Hexen II has.

It isn't signed, so Windows warns you when you open it. "More info" has the way on.
END
    fi
    if [ "$kind" = cli-windows ]; then
        cat << END

On Windows these programs are experimental. What doesn't work there yet:

  bqserver doesn't hear what you type. Give it commands with --command or --config.
  bqagent --with-others waits for your next line before the game goes on.

They aren't signed, so Windows warns you when you open one that you've downloaded.
END
    fi
} > "$to/README.txt"
