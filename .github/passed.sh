#!/bin/sh
# Prints the number of a run on GitHub that went well for this commit, on main, and nothing if there's none. So nobody
# has to do again what it did.
#
#     GH_TOKEN=... sh .github/passed.sh WORKFLOW EVENT
#
# If files of that run are gone, as they are after a week, it counts as none.
set -eu

runs=repos/$GITHUB_REPOSITORY/actions
run=$(gh api "$runs/workflows/$1/runs?head_sha=$GITHUB_SHA&branch=main&event=$2&status=success" \
    --jq '.workflow_runs[0].id // empty')
[ -n "$run" ] || exit 0
[ "$(gh api "$runs/runs/$run/artifacts?per_page=100" --jq 'any(.artifacts[]; .expired)')" = true ] || echo "$run"
