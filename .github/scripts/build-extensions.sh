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

  name="$(basename "$ext")"
  for arch_dir in "${ext}ndll/"*/; do
    [ -d "$arch_dir" ] || continue
    for suffixed in "${arch_dir}${name}-19.ndll" "${arch_dir}${name}-64.ndll"; do
      if [ -f "$suffixed" ] && [ ! -f "${arch_dir}${name}.ndll" ]; then
        cp "$suffixed" "${arch_dir}${name}.ndll"
      fi
    done
  done
done
