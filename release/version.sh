#!/bin/sh
# Prints the version of bqtools, which stands in pkg/tool/version.blood. Blood writes the one in bqplay's package into
# the game for Windows, so this fails if the two aren't the same.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
version=$(sed -n 's/^pub const VERSION: str = "\(.*\)"$/\1/p' "$root/pkg/tool/version.blood" | grep .)
grep -q "^    version: \"$version\"$" "$root/apps/bqplay/package.blood" || {
    echo "version.sh: apps/bqplay/package.blood has another version than $version" >&2
    exit 1
}
echo "$version"
