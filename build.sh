#!/bin/bash
# build.sh — baut NotchIsland.app ohne Xcode-IDE, nur mit den
# kostenlosen Command Line Tools (swift build + codesign).
set -e

APP_NAME="NotchIsland"
BUILD_DIR=".build/release"
APP_BUNDLE="$APP_NAME.app"

echo "→ Baue Release-Binary…"
swift build -c release

echo "→ Baue App-Bundle…"
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

cp "$BUILD_DIR/$APP_NAME" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"
cp Info.plist "$APP_BUNDLE/Contents/Info.plist"

echo "→ Signiere ad-hoc (lokal, ohne Apple Developer Account)…"
codesign --force --deep --sign - --entitlements NotchIsland.entitlements "$APP_BUNDLE"

echo "→ Baue DMG…"
DMG_NAME="$APP_NAME.dmg"
DMG_STAGING="dmg_staging"
rm -rf "$DMG_STAGING" "$DMG_NAME"
mkdir -p "$DMG_STAGING"
cp -R "$APP_BUNDLE" "$DMG_STAGING/"
ln -s /Applications "$DMG_STAGING/Applications"

hdiutil create -volname "$APP_NAME" \
  -srcfolder "$DMG_STAGING" \
  -ov -format UDZO \
  "$DMG_NAME"

rm -rf "$DMG_STAGING"

echo "✓ Fertig: $APP_BUNDLE und $DMG_NAME"
echo "  DMG öffnen mit:  open $DMG_NAME"
echo "  → App im geöffneten Fenster einfach auf 'Applications' ziehen."
echo "  Erststart evtl. per Rechtsklick → Öffnen bestätigen (Gatekeeper)."
