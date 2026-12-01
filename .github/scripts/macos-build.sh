#!/usr/bin/env bash
set -euo pipefail

HXCPP_PATH=$(haxelib path hxcpp | head -n 1 | tr -d '\r')
echo "Found hxcpp at $HXCPP_PATH"
TOOLCHAIN_XML="$HXCPP_PATH/toolchain/mac-toolchain.xml"
if [ -f "$TOOLCHAIN_XML" ]; then
  sed -i '' 's/\${MACOSX_VER}//g' "$TOOLCHAIN_XML"
  echo "Successfully patched $TOOLCHAIN_XML"
fi

SDK_VER=$(xcrun --sdk macosx --show-sdk-version 2>/dev/null || echo "")
echo "Detected macOS SDK version: $SDK_VER"
if [ -n "$SDK_VER" ]; then
  haxelib run lime build mac -nosign "-DMACOSX_VER=$SDK_VER" -final
else
  haxelib run lime build mac -nosign -final
fi
