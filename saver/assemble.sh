#!/bin/zsh
# Builds the two screensaver bundles from the compiled view and the finished day-to-night loops.
set -e
cd /Users/millyschmidt/Dev/grid-hero-lab/saver
out=/Users/millyschmidt/Dev/grid-hero-lab/out/screensaver
mk() { # mk <bundle name> <bundle id> <video>
  b="$out/$1.saver"; rm -rf "$b"; mkdir -p "$b/Contents/MacOS" "$b/Contents/Resources"
  cp GridsightGrid "$b/Contents/MacOS/GridsightGrid"; cp "$3" "$b/Contents/Resources/loop.mp4"
  cat > "$b/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleExecutable</key><string>GridsightGrid</string>
  <key>CFBundleIdentifier</key><string>$2</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleName</key><string>$1</string>
  <key>CFBundlePackageType</key><string>BNDL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>NSPrincipalClass</key><string>GridsightGridView</string>
  <key>NSHumanReadableCopyright</key><string>Gridsight</string>
</dict></plist>
PLIST
  codesign --force --sign - --deep "$b" >/dev/null 2>&1 || true
}
mk "Gridsight Grid" ai.gridsight.screensaver.grid "$out/screensaver-day-to-night.mp4"
mk "Gridsight Grid with logo" ai.gridsight.screensaver.grid-logo "$out/screensaver-day-to-night-logo.mp4"
cd "$out" && rm -f "Gridsight Grid screensavers.zip" && zip -qry "Gridsight Grid screensavers.zip" "Gridsight Grid.saver" "Gridsight Grid with logo.saver" && ls -la
