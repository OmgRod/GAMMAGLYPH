#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:?Usage: build-extensions.sh <windows|mac|linux>}"

if [ ! -d "extensions" ]; then
  exit 0
fi

for ext in extensions/*/; do
  [ -d "$ext" ] || continue
  [ -f "${ext}project/Build.xml" ] || continue

  echo "Building extension: $ext for $TARGET"
  haxelib run lime rebuild "$ext" "$TARGET"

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
