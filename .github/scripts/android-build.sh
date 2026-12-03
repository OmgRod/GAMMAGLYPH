#!/usr/bin/env bash
set -euo pipefail

MODE="${1:?Usage: android-build.sh <unsigned|signed-apk|signed-aab>}"
KEYSTORE_FILE="$RUNNER_TEMP/upload-keystore.jks"

cleanup() {
  rm -f "$KEYSTORE_FILE"
}
trap cleanup EXIT

export ANDROID_NDK_ROOT="$ANDROID_HOME/ndk/21.4.7075529"
export ANDROID_NDK_HOME="$ANDROID_HOME/ndk/21.4.7075529"

if [ "$MODE" = "unsigned" ]; then
  haxelib run lime build android -D ANDROID_SETUP -final

  APK_PATH=$(find export/android/bin/app/build/outputs/apk -name "*.apk" 2>/dev/null | head -n 1 || true)
  if [ -z "$APK_PATH" ]; then
    APK_PATH=$(find export/android -name "*.apk" 2>/dev/null | head -n 1 || true)
  fi
  if [ -z "$APK_PATH" ] || [ ! -f "$APK_PATH" ]; then
    echo "Error: No APK found!"
    find export/android -maxdepth 6 || true
    exit 1
  fi

  echo "Found APK at $APK_PATH"
  mkdir -p export
  cp "$APK_PATH" export/gammaglyph-unsigned.apk
  ls -lh export/gammaglyph-unsigned.apk
  exit 0
fi

if [ -z "${KEYSTORE_BASE64:-}" ]; then
  echo "KEYSTORE_BASE64 not set; generating temporary test keystore..."
  KEYSTORE_PASSWORD="android"
  KEY_ALIAS="androiddebugkey"
  KEY_PASSWORD="android"
  keytool -genkeypair -v \
    -keystore "$KEYSTORE_FILE" \
    -storepass "$KEYSTORE_PASSWORD" \
    -alias "$KEY_ALIAS" \
    -keypass "$KEY_PASSWORD" \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US"
else
  echo "$KEYSTORE_BASE64" | base64 --decode > "$KEYSTORE_FILE"
fi

haxelib run lime build android -D ANDROID_SETUP -D GOOGLE_PLAY_GAMES -final
cd export/android/bin
chmod +x gradlew

if [ "$MODE" = "signed-apk" ]; then
  ./gradlew assembleRelease \
    -Pandroid.injected.signing.store.file="$KEYSTORE_FILE" \
    -Pandroid.injected.signing.store.password="$KEYSTORE_PASSWORD" \
    -Pandroid.injected.signing.key.alias="$KEY_ALIAS" \
    -Pandroid.injected.signing.key.password="$KEY_PASSWORD"
  cd ../../..

  APK_PATH=$(find export/android/bin/app/build/outputs/apk/release -name "*.apk" 2>/dev/null | head -n 1 || true)
  if [ -z "$APK_PATH" ] || [ ! -f "$APK_PATH" ]; then
    echo "Error: Signed APK not found!"
    find export/android/bin/app/build/outputs -maxdepth 5 || true
    exit 1
  fi

  mkdir -p export
  cp "$APK_PATH" export/gammaglyph-signed.apk
  "$ANDROID_HOME/build-tools/33.0.1/apksigner" verify --verbose --print-certs export/gammaglyph-signed.apk
elif [ "$MODE" = "signed-aab" ]; then
  ./gradlew bundleRelease \
    -Pandroid.injected.signing.store.file="$KEYSTORE_FILE" \
    -Pandroid.injected.signing.store.password="$KEYSTORE_PASSWORD" \
    -Pandroid.injected.signing.key.alias="$KEY_ALIAS" \
    -Pandroid.injected.signing.key.password="$KEY_PASSWORD"
  cd ../../..

  AAB_PATH=$(find export/android/bin/app/build/outputs/bundle/release -name "*.aab" 2>/dev/null | head -n 1 || true)
  if [ -z "$AAB_PATH" ] || [ ! -f "$AAB_PATH" ]; then
    echo "Error: Signed AAB not found!"
    find export/android/bin/app/build/outputs -maxdepth 5 || true
    exit 1
  fi

  mkdir -p export
  cp "$AAB_PATH" export/gammaglyph-googleplay.aab
  jarsigner -verify -verbose -certs export/gammaglyph-googleplay.aab
else
  echo "Error: Unknown mode '$MODE'"
  exit 1
fi
