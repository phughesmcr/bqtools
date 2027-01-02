#!/bin/sh
# Prints the number of a run on GitHub that went well for this commit, on main, and nothing if there's none. So nobody
# has to do again what it did.
#
#     GH_TOKEN=... sh .github/passed.sh WORKFLOW EVENT [FILES]
#
# FILES is what the names of the files that are needed from it start with. If they're gone, as they are after a week,
# the run counts as none.
set -eu

runs=repos/$GITHUB_REPOSITORY/actions
run=$(gh api "$runs/workflows/$1/runs?head_sha=$GITHUB_SHA&branch=main&event=$2&status=success" \
    --jq '.workflow_runs[0].id // empty')
[ -n "$run" ] || exit 0
if [ -n "${3:-}" ]; then
    # GitHub lists those that are gone for a while, and then no more.
    left=$(gh api "$runs/runs/$run/artifacts?per_page=100" \
        --jq "[.artifacts[] | select(.name | startswith(\"$3\")) | .expired] | length > 0 and (any | not)")
    [ "$left" = true ] || exit 0
fi
echo "$run"
