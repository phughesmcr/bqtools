#!/bin/sh
# Makes something to double-click out of bqplay: bqtools.app on a Mac, on Linux an archive with a program for the
# desktop's menu, and on Windows a folder with the game in it. They go into the folder that it runs in. A Mac needs Blood
# and Xcode 26 for it, and Linux what docs/building.md lists. `release/build.sh` makes the downloads with it.
#
#     sh apps/bqplay/app.sh
set -eu

here=$PWD
root=$(cd "$(dirname "$0")/../.." && pwd)
version=$(sh "$root/release/version.sh")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

ending=
case $(uname) in MINGW64_NT-*) ending=.exe ;; esac
(cd "$root" && blood build bqplay.main --lto "${LTO:-full}" -o "$work/bqplay$ending")

case $(uname) in
MINGW64_NT-*)
    # Blood writes it into the program, for whoever looks at its properties.
    grep -q "^    version: \"$version\"$" "$root/apps/bqplay/package.blood" || {
        echo "app.sh: apps/bqplay/package.blood has another version than $version" >&2
        exit 1
    }
    folder=bqtools-game-$version-windows-x86_64
    rm -rf "$here/$folder"
    mkdir "$here/$folder"
    cp "$work/bqplay.exe" "$here/$folder/"
    sh "$root/release/papers.sh" "$here/$folder" game-windows
    # A game for those without Quake.
    sh "$root/examples/horde/make.sh" "$here/$folder/horde"
    echo "made $here/$folder"
    exit
    ;;
esac

if [ "$(uname)" != Darwin ]; then
    # The folders are those of `~/.local` and `/usr/local`, where desktops look for programs.
    id=io.github.phughesmcr.bqtools
    tree=$work/tree
    mkdir -p "$tree/bin" "$tree/share/applications" "$tree/share/icons/hicolor/scalable/apps" "$tree/share/doc/bqtools"
    cp "$work/bqplay" "$tree/bin/"
    cp "$root/assets/icon.svg" "$tree/share/icons/hicolor/scalable/apps/$id.svg"
    sh "$root/release/papers.sh" "$tree/share/doc/bqtools" game-linux
    # A game for those without Quake. `share/bqtools/horde` itself would be where a player's saves of it go.
    sh "$root/examples/horde/make.sh" "$tree/share/bqtools/games/horde"
    # Not every desktop has ~/.local/bin among the folders of its programs.
    cat > "$tree/share/applications/$id.desktop" <<'END'
[Desktop Entry]
Type=Application
Name=bqtools
Comment=Plays Quake
Exec=sh -c "PATH=\\$HOME/.local/bin:\\$PATH exec bqplay"
Icon=io.github.phughesmcr.bqtools
Terminal=false
Categories=Game;ActionGame;
StartupWMClass=bqplay
END
    archive=bqtools-game-$version-linux-$(uname -m | sed s/aarch64/arm64/).tar.gz
    sh "$root/release/tar.sh" "$here/$archive" "$tree" bin share
    echo "made $here/$archive, for: tar -xzf $archive -C ~/.local"
    exit
fi

app=$work/bqtools.app
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$work/bqplay" "$app/Contents/MacOS/"
sh "$root/release/papers.sh" "$app/Contents/Resources"
# A game for those without Quake.
sh "$root/examples/horde/make.sh" "$app/Contents/Resources/horde"
# macOS 26 draws the icon's layers itself, and older ones show a picture of them.
xcrun actool "$root/assets/icon.icon" --compile "$app/Contents/Resources" --app-icon icon \
    --platform macosx --target-device mac --minimum-deployment-target 15.0 \
    --output-partial-info-plist "$work/icon.plist" > "$work/log" || { cat "$work/log" >&2; exit 1; }
cat > "$app/Contents/Info.plist" <<END
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key><string>io.github.phughesmcr.bqtools</string>
    <key>CFBundleName</key><string>bqtools</string>
    <key>CFBundleExecutable</key><string>bqplay</string>
    <key>CFBundleIconFile</key><string>icon</string>
    <key>CFBundleIconName</key><string>icon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>$version</string>
    <key>CFBundleVersion</key><string>$version</string>
    <key>LSMinimumSystemVersion</key><string>15.0</string>
    <key>LSApplicationCategoryType</key><string>public.app-category.action-games</string>
    <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
END
# Signed by nobody, which is enough on the Mac that made it. `runtime` has the system hold it to the rules for signed apps,
# and it needs no exception from them. `release/sign.sh` signs it for others.
codesign --force --options runtime --sign - "$app" 2> "$work/log" || { cat "$work/log" >&2; exit 1; }
rm -rf "$here/bqtools.app"
mv "$app" "$here/"
echo "made $here/bqtools.app"
