#!/bin/sh
# Tests what holds a page against the programs: the tests that read one, and those of the trailer's film.
#
#     sh .github/pages.sh
set -eu

cd "$(dirname "$0")/.."
# A test that reads a page names its file. Should none be found, this runs all tests.
packages=$(git grep -lF '.md"' -- '*_tests.blood' ':!trailer' | cut -d/ -f1,2 | sort -u)
blood test --all-reaching $packages
sh .github/trailer.sh
