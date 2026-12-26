#!/bin/sh
# Clang for `ui`'s own C on Linux: `BLOOD_CC="$PWD/apps/bqwindow/cc.sh" blood build bqwindow.main`.
#
# Blood 0.0.22 has Clang refuse assembly in the C of other packages. `ui` has some, which names the libraries that it
# needs, and only LLD reads that. A `wgpu-native` that isn't there stops the build, as there would be no window without.
clang=$(command -v clang-19 || command -v clang) || { echo "cc.sh: there's no Clang" >&2; exit 1; }
for flag do
    shift
    [ "$flag" = -fno-gnu-inline-asm ] || set -- "$@" "$flag"
done
exec "$clang" -Wno-unused-command-line-argument -fuse-ld=lld -DUI_LINUX_HAS_WGPU=1 "$@"
