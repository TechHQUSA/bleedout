#!/bin/sh
# Builds Bleedout.app into ./dist. Run on the Mac.
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.blood/bin:$PATH"
app=dist/Bleedout.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
blood pkg fetch
# Smallest code everywhere except the busy parts listed in the recording (see record-profile.sh).
blood build bleedout.main --release --opt=z --lto=full --pgo=use=assets/bleedout.profdata -o "$app/Contents/MacOS/Bleedout"
mkdir -p "$app/Contents/Resources"
cp assets/Bleedout.icns "$app/Contents/Resources/Bleedout.icns"
cat > "$app/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Bleedout</string>
<key>CFBundleIconFile</key><string>Bleedout</string>
<key>CFBundleIdentifier</key><string>com.techhq.bleedout</string>
<key>CFBundleName</key><string>Bleedout</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>NSHighResolutionCapable</key><true/>
<key>NSDownloadsFolderUsageDescription</key><string>Bleedout shows your downloads so you can keep or cut them.</string>
<key>NSNetworkVolumesUsageDescription</key><string>Bleedout moves the files you keep to the folders you chose, even when those are on a network drive.</string>
<key>NSDesktopFolderUsageDescription</key><string>Bleedout shows the screenshots on your Desktop so you can keep or cut them.</string>
</dict></plist>
P
strip "$app/Contents/MacOS/Bleedout" 2>/dev/null
codesign --force --sign - "$app"
echo "Built $app"
