#!/bin/sh
# Builds "Prep Notebook.app" (Apple Silicon + Intel) and PrepNotebook.dmg into mac/dist/.
# Needs only Apple's Command Line Tools (swiftc, hdiutil, codesign, iconutil, sips).
set -e
cd "$(dirname "$0")"
ROOT=..
VERSION=${VERSION:-1.0}
DIST=dist
APP="$DIST/Prep Notebook.app"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

(cd "$ROOT" && ./build.sh)
rm -rf "$DIST"; mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/web"

echo "Compiling…"
for arch in arm64 x86_64; do
  swiftc -O -target "$arch-apple-macos12.0" -o "$WORK/app-$arch" main.swift
done
lipo -create -output "$APP/Contents/MacOS/PrepNotebook" "$WORK/app-arm64" "$WORK/app-x86_64"

echo "Icon…"
swift make-icon.swift "$WORK/icon.png"
mkdir "$WORK/AppIcon.iconset"
for s in 16 32 128 256 512; do
  sips -z $s $s "$WORK/icon.png" --out "$WORK/AppIcon.iconset/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) "$WORK/icon.png" --out "$WORK/AppIcon.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns -o "$APP/Contents/Resources/AppIcon.icns" "$WORK/AppIcon.iconset"

cp "$ROOT/index.html" "$APP/Contents/Resources/web/"
cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Prep Notebook</string>
  <key>CFBundleDisplayName</key><string>Prep Notebook</string>
  <key>CFBundleIdentifier</key><string>io.github.viveksinghub.prepbook</string>
  <key>CFBundleExecutable</key><string>PrepNotebook</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSMinimumSystemVersion</key><string>12.0</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.education</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSHumanReadableCopyright</key><string>Prep Notebook</string>
</dict></plist>
EOF

# Ad-hoc signature (no Apple Developer ID): runs, but friends must allow it once in Privacy & Security.
codesign --force --deep --sign - "$APP"

echo "Disk image…"
mkdir "$WORK/dmg"
cp -R "$APP" "$WORK/dmg/"
ln -s /Applications "$WORK/dmg/Applications"
hdiutil create -quiet -volname "Prep Notebook" -srcfolder "$WORK/dmg" -fs HFS+ -format UDZO -ov "$DIST/PrepNotebook.dmg"
ls -lh "$DIST"
