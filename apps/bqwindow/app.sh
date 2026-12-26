#!/bin/sh
# Makes something to double-click out of bqwindow: bqtools.app on a Mac, and bqtools.desktop on Linux. Both go into the
# folder that it runs in. It needs Blood, and nothing else that the system doesn't have.
#
#     sh apps/bqwindow/app.sh
set -eu

here=$PWD
root=$(cd "$(dirname "$0")/../.." && pwd)
version=$(sed -n 's/^ *version: "\(.*\)".*/\1/p' "$root/apps/bqwindow/package.blood")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

(cd "$root" && blood build bqwindow.main -o "$work/bqwindow")

if [ "$(uname)" != Darwin ]; then
    mkdir -p "$here/bqtools"
    cp "$work/bqwindow" "$root/assets/icon.svg" "$root/LICENSE" "$root/COPYRIGHT" "$here/bqtools/"
    cat > "$here/bqtools.desktop" <<END
[Desktop Entry]
Type=Application
Name=bqtools
Comment=Plays Quake
Exec="$here/bqtools/bqwindow"
Icon=$here/bqtools/icon.svg
Terminal=false
Categories=Game;ActionGame;
END
    chmod +x "$here/bqtools.desktop"
    echo "made $here/bqtools.desktop, which starts the program in $here/bqtools"
    exit
fi

app=$work/bqtools.app
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$work/bqtools.iconset"
cp "$work/bqwindow" "$app/Contents/MacOS/"
cp "$root/LICENSE" "$root/COPYRIGHT" "$app/Contents/Resources/"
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
