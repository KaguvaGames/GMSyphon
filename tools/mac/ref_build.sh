#!/bin/bash
# Builds tools/ref/out/SyphonRef.app, the reference Syphon program of the autotest, with the stock Syphon sources.
# (An app, because programs only meet through Syphon inside the same desktop session: open starts it there.)
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TP="$ROOT/source/GMSyphon_gml/extensions/GMSyphon/source/third_party"
APP="$ROOT/tools/ref/out/SyphonRef.app"
rm -rf "$APP"; mkdir -p "$APP/Contents/MacOS"
cat > "$APP/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>SyphonRef</string>
<key>CFBundleIdentifier</key><string>com.gmsyphon.ref</string>
<key>CFBundleName</key><string>SyphonRef</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
clang -fobjc-arc -w -O1 -DGL_SILENCE_DEPRECATION -DSYPHON_CORE_SHARE=1 -I"$TP" -I"$TP/Syphon" -include "$TP/Syphon/Syphon_Prefix.pch" \
    "$ROOT/tools/ref/syphon_ref.m" "$TP/Syphon"/*.m "$TP/Syphon"/*.c -framework Cocoa -framework OpenGL -framework IOSurface \
    -o "$APP/Contents/MacOS/SyphonRef"
codesign -s - -f "$APP" 2>/dev/null
echo "built $APP"
