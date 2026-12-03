#!/usr/bin/env bash
set -euo pipefail

WITH_HXCPP="${1:-}"

haxelib --always install hmm --quiet
haxelib --always run hmm install

if [ "$WITH_HXCPP" = "--with-hxcpp" ]; then
  haxelib --always install hxcpp 4.3.2 --quiet
fi
