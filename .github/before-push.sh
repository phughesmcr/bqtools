#!/bin/sh
# Checks what's about to go to main: that it's all committed, signed and after what's there, that it names nothing
# private and brings no large or foreign files, that links work, and that Blood has nothing against it.
#
#     sh .github/before-push.sh [--text]
#
# With --text it leaves out Blood, for changes to text alone. The tests that read a page are in .github/pages.sh then.
# It pushes nothing.
#
# What's private is different for everybody, so it isn't written here. This keeps an expression for it in the settings
# of your clone, which all its worktrees share:
#
#     git config bqtools.private 'a name|an address'
#
# If another computer runs your tests, this keeps the command for it in the same place:
#
#     git config bqtools.test 'ssh ...'
set -eu

cd "$(dirname "$0")/.."

fail() {
    echo "before-push.sh: $1" >&2
    exit 1
}

case "${1:-}" in
'' | --text) ;;
*) fail "there's only --text" ;;
esac

[ -z "$(git status --porcelain)" ] || fail "something isn't committed"
git fetch -q origin main
new=origin/main..HEAD
git merge-base --is-ancestor origin/main HEAD || fail "main has gone on. Rebase onto it first"
[ -z "$(git rev-list --merges $new)" ] || fail "main has no merges. Rebase instead"

unsigned=$(git log --format='%G? %h %s' $new | grep -v '^[GU] ' || true)
[ -z "$unsigned" ] || fail "these aren't signed: $unsigned"
strangers=$(git log --format='%ae %h' $new | grep -vF "$(git config user.email) " || true)
[ -z "$strangers" ] || fail "these are by another address: $strangers"

# Where this computer keeps things, and what its owner calls private, in what's added and in what commits say.
private=$(git config bqtools.private || true)
commits=$(git log --format=%B $new)
changes=$(git diff origin/main HEAD)
said=$(printf '%s\n' "$commits" && { printf '%s\n' "$changes" | grep '^+' || true; })
for secret in "$HOME" "$(pwd)"; do
    if printf '%s\n' "$said" | grep -nF -- "$secret"; then fail "that names a folder of this computer"; fi
done
if [ -z "$private" ]; then
    echo "before-push.sh: bqtools.private isn't set, so nobody looked for that" >&2
elif printf '%s\n' "$said" | grep -niE -- "$private"; then
    fail "that's private"
fi

# Files that only a game has, and any above 1 MB, need a person to look.
added=$(git diff --name-only --diff-filter=A origin/main HEAD)
while read -r file; do
    [ -n "$file" ] || continue
    case $file in
    *.pak | *.pk3 | *.kpf | *.wad | *.bsp | *.mdl | *.md[235] | *.spr | *.lmp | *.wav | *.ogg | *.mp3 | *.flac | *.opus | *.dem | *.sav)
        fail "$file looks like a game's. If it's ours, push it by hand"
        ;;
    esac
    [ "$(wc -c <"$file")" -le 1000000 ] || fail "$file is above 1 MB"
done <<END
$added
END

python3 .github/links.py

if [ "${1:-}" != --text ]; then
    blood pkg fetch
    blood check
    sh .github/lint.sh
    sh .github/trailer.sh
    sh -c "$(git config bqtools.test || echo 'blood test --all-reaching')"
fi
echo "Ready to push: $(git rev-list --count $new) new commits"
