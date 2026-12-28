#!/bin/sh
# Builds Cull.app into ./dist. Run on the Mac.
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.blood/bin:$PATH"
app=dist/Cull.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
blood pkg fetch
# Smallest code everywhere except the busy parts listed in the recording (see record-profile.sh).
blood build cull.main --release --opt=z --lto=full --pgo=use=assets/cull.profdata -o "$app/Contents/MacOS/Cull"
mkdir -p "$app/Contents/Resources"
cp assets/Cull.icns "$app/Contents/Resources/Cull.icns"
cat > "$app/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Cull</string>
<key>CFBundleIconFile</key><string>Cull</string>
<key>CFBundleIdentifier</key><string>com.techhq.cull</string>
<key>CFBundleName</key><string>Cull</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>NSHighResolutionCapable</key><true/>
<key>NSDownloadsFolderUsageDescription</key><string>Cull shows your downloads so you can keep or cut them.</string>
<key>NSNetworkVolumesUsageDescription</key><string>Cull moves the files you keep to the folders you chose, such as your 3D Prints share.</string>
<key>NSDesktopFolderUsageDescription</key><string>Cull shows the screenshots on your Desktop so you can keep or cut them.</string>
</dict></plist>
P
strip "$app/Contents/MacOS/Cull" 2>/dev/null
codesign --force --sign - "$app"
echo "Built $app"
