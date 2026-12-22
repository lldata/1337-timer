#!/bin/zsh
# Builds "1337 Timer.app" next to this script with the system Swift compiler.
set -e
cd "${0:A:h}"
APP="1337 Timer.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc -O -swift-version 5 Sources/*.swift -o "$APP/Contents/MacOS/Timer1337" \
  -framework AppKit -framework Carbon
cp -R Resources/*.lproj Resources/Fonts "$APP/Contents/Resources/"
# The icon: the asset catalog's PNGs carry the names iconutil wants.
ICONSET=$(mktemp -d)/AppIcon.iconset
mkdir -p "$ICONSET"
cp Resources/Assets.xcassets/AppIcon.appiconset/*.png "$ICONSET/"
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"
rm -rf "${ICONSET:h}"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleName</key><string>1337 Timer</string>
  <key>CFBundleDisplayName</key><string>1337 Timer</string>
  <key>CFBundleIdentifier</key><string>dk.lldata.Timer1337</string>
  <key>CFBundleExecutable</key><string>Timer1337</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - --entitlements Timer1337.entitlements "$APP" >/dev/null
echo "Built $PWD/$APP"
