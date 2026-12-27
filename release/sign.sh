#!/bin/sh
# Signs the Mac's archives in dist/ for people who download them, has Apple notarise them, and puts them back in
# place. The archives come from `release/build.sh` or from a draft on GitHub. CONTRIBUTING.md has the whole way to a
# release.
#
#     SIGN_AS='Developer ID Application: NAME (TEAM)' NOTARY_PROFILE=bqtools sh release/sign.sh
#
# SIGN_AS is the certificate's whole name, as `security find-identity -v -p codesigning` prints it. If that one isn't
# there, nothing gets signed, whatever else is. NOTARY_PROFILE is the name that `xcrun notarytool store-credentials`
# has stored
# the login to Apple under, in the keychain NOTARY_KEYCHAIN if that's set. SIGN_AS=- goes the same way without a
# certificate and without Apple, to try this script.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
version=$(sh "$root/release/version.sh")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

fail() {
    echo "sign.sh: $1" >&2
    exit 1
}

identity=${SIGN_AS:-}
[ -n "$identity" ] || fail "SIGN_AS has to name a certificate"
if [ "$identity" != - ]; then
    [ -n "${NOTARY_PROFILE:-}" ] || fail "NOTARY_PROFILE has to name a profile of notarytool"
    case $identity in "Developer ID Application: "*) ;; *) fail "SIGN_AS isn't a Developer ID Application" ;; esac
    # By its fingerprint, as `codesign` would also take another whose name only has these words in it.
    identity=$(security find-identity -v -p codesigning | grep -F "\"$SIGN_AS\"" | awk '{ print $2 }' | sort -u)
    [ "$(printf '%s' "$identity" | wc -w)" -eq 1 ] || fail "there isn't exactly one certificate of that name here"
fi

sign() {
    if [ "$identity" = - ]; then
        codesign --force --options runtime --sign - "$@"
    else
        codesign --force --options runtime --timestamp --sign "$identity" "$@"
    fi
}

# Sends a ZIP to Apple, and waits for the answer.
notarise() {
    if [ "$identity" = - ]; then return; fi
    xcrun notarytool submit "$1" --keychain-profile "$NOTARY_PROFILE" ${NOTARY_KEYCHAIN:+--keychain "$NOTARY_KEYCHAIN"} --wait |
        tee "$work/answer"
    grep -q 'status: Accepted' "$work/answer" || fail "Apple refused it. \`xcrun notarytool log ID\` says why"
}

is_notarised() {
    [ "$identity" = - ] || codesign --verify --strict --check-notarization -R=notarized "$1"
}

game=$root/dist/bqtools-game-$version-macos-arm64.zip
cli=$root/dist/bqtools-cli-$version-macos-arm64.tar.gz
[ -f "$game" ] && [ -f "$cli" ] || fail "dist/ hasn't both archives of version $version for the Mac"

app=$work/bqtools.app
ditto -x -k "$game" "$work"
sign "$app"
ditto -c -k --norsrc --keepParent "$app" "$work/game.zip"
notarise "$work/game.zip"
if [ "$identity" != - ]; then
    # With Apple's ticket in the app, a Mac without a network knows it too. A program alone has no place for one.
    xcrun stapler staple "$app"
    ditto -c -k --norsrc --keepParent "$app" "$work/game.zip"
fi
is_notarised "$app"

tar -xzf "$cli" -C "$work"
folder=$(basename "$cli" .tar.gz)
for program in "$work/$folder"/b* "$work/$folder"/q*; do
    sign --identifier "io.github.phughesmcr.bqtools.$(basename "$program")" "$program"
done
ditto -c -k --norsrc --keepParent "$work/$folder" "$work/cli.zip"
notarise "$work/cli.zip"
for program in "$work/$folder"/b* "$work/$folder"/q*; do is_notarised "$program"; done
sh "$root/release/tar.sh" "$work/cli.tar.gz" "$work" "$folder"

# Only now, with all of it signed.
mv "$work/game.zip" "$game"
mv "$work/cli.tar.gz" "$cli"
cd "$root/dist"
shasum -a 256 bqtools-* > SHA256SUMS
echo "signed $game"
echo "signed $cli"
