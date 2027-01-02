#!/bin/sh
# Checks and tests the trailer. The tests of its film also hold some of docs/ against it. It isn't a member of the
# workspace, so this makes it one for a while.
#
#     sh .github/trailer.sh
set -eu

cd "$(dirname "$0")/.."
git diff --quiet HEAD -- workspace.blood package.lock || {
    echo "trailer.sh: workspace.blood or package.lock has changes that this would undo" >&2
    exit 1
}
trap 'git checkout -q workspace.blood package.lock' EXIT
perl -pi -e 's|"bench"|"bench", "trailer/*"|' workspace.blood
blood pkg lock
blood check trailer/film trailer/shoot trailer/shots
blood test trailer/film trailer/shots
