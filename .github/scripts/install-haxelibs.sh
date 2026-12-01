#!/usr/bin/env bash
set -euo pipefail

WITH_HXCPP="${1:-}"

haxelib --always install lime 8.3.2 --quiet
haxelib --always install openfl 9.5.2 --quiet
haxelib --always install flixel 6.2.1 --quiet
haxelib --always install flixel-addons 4.0.2 --quiet
haxelib --always install flixel-ui 2.6.5 --quiet
haxelib --always install newgrounds 2.0.3 --quiet

if [ "$WITH_HXCPP" = "--with-hxcpp" ]; then
  haxelib --always install hxcpp 4.3.2 --quiet
fi
