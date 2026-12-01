#!/usr/bin/env bash
set -euo pipefail

yes | sdkmanager --licenses || true
sdkmanager --install \
  "ndk;21.4.7075529" \
  "cmake;3.10.2.4988404" \
  "build-tools;33.0.1" \
  "platforms;android-33"

haxelib run lime config ANDROID_SDK "$ANDROID_HOME"
haxelib run lime config ANDROID_NDK_ROOT "$ANDROID_HOME/ndk/21.4.7075529"
haxelib run lime config ANDROID_SETUP true
haxelib run lime config
