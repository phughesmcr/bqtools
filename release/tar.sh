#!/bin/sh
# Packs things from a folder, without the name of who does it.
#
#     sh release/tar.sh ARCHIVE FOLDER THING...
set -eu

archive=$1
folder=$2
shift 2
if tar --version | grep -q GNU; then
    tar -czf "$archive" --owner=0 --group=0 --sort=name -C "$folder" "$@"
else
    # That of a Mac would add files of its own for what the disk notes beside each.
    COPYFILE_DISABLE=1 tar -czf "$archive" --uid 0 --gid 0 --uname root --gname root --no-xattrs -C "$folder" "$@"
fi
