#!/usr/bin/env bash
set -euo pipefail

APP_PATH="export/ios/build/Release-iphoneos/GAMMAGLYPH.app"
if [ ! -d "$APP_PATH" ]; then
  APP_PATH=$(find export/ios -name "GAMMAGLYPH.app" -type d | head -n 1)
fi

if [ -z "$APP_PATH" ] || [ ! -d "$APP_PATH" ]; then
  echo "Error: GAMMAGLYPH.app not found in export/ios/build/Release-iphoneos!"
  find export/ios -maxdepth 4 || true
  exit 1
fi

echo "Packaging $APP_PATH into IPA..."
rm -rf Payload export/gammaglyph.ipa
mkdir -p Payload
cp -R "$APP_PATH" Payload/
zip -qr export/gammaglyph.ipa Payload
rm -rf Payload
echo "Successfully created export/gammaglyph.ipa"
ls -lh export/gammaglyph.ipa
