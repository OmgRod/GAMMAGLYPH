#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:?Usage: build-extensions.sh <windows|mac|linux>}"

if [ ! -d "extensions" ]; then
  exit 0
fi

if [ "$TARGET" = "mac" ]; then
  HXCPP_PATH=$(haxelib path hxcpp | head -n 1 | tr -d '\r')
  TOOLCHAIN_XML="$HXCPP_PATH/toolchain/mac-toolchain.xml"
  if [ -f "$TOOLCHAIN_XML" ]; then
    sed -i '' 's/\${MACOSX_VER}//g' "$TOOLCHAIN_XML"
    echo "Patched $TOOLCHAIN_XML"
  fi
fi

for ext in extensions/*/; do
  [ -d "$ext" ] || continue
  [ -f "${ext}project/Build.xml" ] || continue

  echo "Building extension: $ext for $TARGET"
  if [ "$TARGET" = "mac" ]; then
    haxelib run lime rebuild "$ext" mac
    haxelib run lime rebuild "$ext" mac -DHXCPP_ARM64
    ls -la "${ext}ndll/" || true
  else
    haxelib run lime rebuild "$ext" "$TARGET"
  fi

  if [ "$TARGET" = "windows" ]; then
    name="$(basename "$ext")"
    for arch in Windows Windows64; do
      ndll_dir="${ext}ndll/${arch}"
      if [ -f "${ndll_dir}/${name}-19.ndll" ] && [ ! -f "${ndll_dir}/${name}.ndll" ]; then
        cp "${ndll_dir}/${name}-19.ndll" "${ndll_dir}/${name}.ndll"
      fi
    done
  fi
done
