#!/bin/sh
# Prints the version of bqtools, which stands in one place: pkg/tool/version.blood.
set -eu
sed -n 's/^pub const VERSION: str = "\(.*\)"$/\1/p' "$(dirname "$0")/../pkg/tool/version.blood" | grep .
