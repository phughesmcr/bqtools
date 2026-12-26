#!/bin/sh
# Makes something to double-click out of bqwindow: bqtools.app on a Mac, and on Linux an archive with a program for the
# desktop's menu. Both go into the folder that it runs in. A Mac needs only Blood for it, and Linux what the README lists.
#
#     sh apps/bqwindow/app.sh
set -eu

here=$PWD
root=$(cd "$(dirname "$0")/../.." && pwd)
version=$(sed -n 's/^ *version: "\(.*\)".*/\1/p' "$root/apps/bqwindow/package.blood")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# The Clang of a Mac is fine as it is.
[ "$(uname)" = Darwin ] || export BLOOD_CC="${BLOOD_CC:-$root/apps/bqwindow/cc.sh}"
(cd "$root" && blood build bqwindow.main -o "$work/bqwindow")

# What others wrote in it is under licences that want to come along.
licences() { cat "$root/COPYRIGHT" "$root"/vendor/*/LICENSE; }

if [ "$(uname)" != Darwin ]; then
    # The folders are those of `~/.local` and `/usr/local`, where desktops look for programs.
    id=io.github.phughesmcr.bqtools
    tree=$work/tree
    mkdir -p "$tree/bin" "$tree/share/applications" "$tree/share/icons/hicolor/scalable/apps" "$tree/share/doc/bqtools"
    cp "$work/bqwindow" "$tree/bin/"
    cp "$root/assets/icon.svg" "$tree/share/icons/hicolor/scalable/apps/$id.svg"
    cp "$root/LICENSE" "$tree/share/doc/bqtools/"
    licences > "$tree/share/doc/bqtools/COPYRIGHT"
    # Not every desktop has ~/.local/bin among the folders of its programs.
    cat > "$tree/share/applications/$id.desktop" <<'END'
[Desktop Entry]
Type=Application
Name=bqtools
Comment=Plays Quake
Exec=sh -c "PATH=\\$HOME/.local/bin:\\$PATH exec bqwindow"
Icon=io.github.phughesmcr.bqtools
Terminal=false
Categories=Game;ActionGame;
StartupWMClass=bqwindow
END
    archive=bqtools-$version-linux-$(uname -m).tar.gz
    tar -czf "$here/$archive" --owner=0 --group=0 -C "$tree" bin share
    echo "made $here/$archive, for: tar -xzf $archive -C ~/.local"
    exit
fi

app=$work/bqtools.app
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$work/bqtools.iconset"
cp "$work/bqwindow" "$app/Contents/MacOS/"
cp "$root/LICENSE" "$app/Contents/Resources/"
licences > "$app/Contents/Resources/COPYRIGHT"
for size in 16 32 128 256 512; do
    for scale in 1 2; do
        name=icon_${size}x$size$([ $scale = 1 ] || echo @2x).png
        pixels=$((size * scale))
        sips -s format png --resampleHeightWidth $pixels $pixels "$root/assets/icon.svg" --out "$work/bqtools.iconset/$name" > "$work/log"
    done
done
iconutil -c icns -o "$app/Contents/Resources/bqtools.icns" "$work/bqtools.iconset"
cat > "$app/Contents/Info.plist" <<END
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key><string>io.github.phughesmcr.bqtools</string>
    <key>CFBundleName</key><string>bqtools</string>
    <key>CFBundleExecutable</key><string>bqwindow</string>
    <key>CFBundleIconFile</key><string>bqtools</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>$version</string>
    <key>CFBundleVersion</key><string>$version</string>
    <key>LSMinimumSystemVersion</key><string>15.0</string>
    <key>LSApplicationCategoryType</key><string>public.app-category.action-games</string>
    <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
END
# Signed by nobody, which is enough on the Mac that made it.
codesign --force --sign - "$app" 2> "$work/log" || { cat "$work/log" >&2; exit 1; }
rm -rf "$here/bqtools.app"
mv "$app" "$here/"
echo "made $here/bqtools.app"
