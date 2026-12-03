@echo off
setlocal enabledelayedexpansion

echo ============================================
echo  GAMMAGLYPH Android + Google Play Games Test
echo ============================================

set "KEYSTORE_FILE=%TEMP%\gammaglyph-test-%RANDOM%.jks"
set "KEYSTORE_PASS=testpass%RANDOM%"
set "KEY_ALIAS=testkey"
set "KEY_PASS=%KEYSTORE_PASS%"

echo.
echo [1/3] Generating temporary random keystore...
keytool -genkeypair -v ^
  -keystore "%KEYSTORE_FILE%" ^
  -storepass "%KEYSTORE_PASS%" ^
  -alias "%KEY_ALIAS%" ^
  -keypass "%KEY_PASS%" ^
  -keyalg RSA -keysize 2048 -validity 10000 ^
  -dname "CN=GAMMAGLYPH Test,O=Test,C=US"
if errorlevel 1 (
  echo Failed to generate keystore. Ensure keytool is in PATH.
  goto :cleanup_fail
)

echo.
echo [2/3] Building Google Play Games Android (with -DGOOGLE_PLAY_GAMES)...
haxelib run lime build android -DANDROID_SETUP -DGOOGLE_PLAY_GAMES -DHXCPP_NO_PRECOMPILED_HEADERS -final
if errorlevel 1 (
  echo Google Play Games Android build failed!
  goto :cleanup_fail
)

echo.
echo [3/3] Signing Google Play Games APK...
pushd export\android\bin
call gradlew.bat assembleRelease ^
  -Pandroid.injected.signing.store.file="%KEYSTORE_FILE%" ^
  -Pandroid.injected.signing.store.password="%KEYSTORE_PASS%" ^
  -Pandroid.injected.signing.key.alias="%KEY_ALIAS%" ^
  -Pandroid.injected.signing.key.password="%KEY_PASS%"
set "GRADLE_ERR=%errorlevel%"
popd
if not "%GRADLE_ERR%"=="0" (
  echo Gradle assembleRelease failed!
  goto :cleanup_fail
)

set "APK_PATH="
for /r "export\android\bin\app\build\outputs\apk\release" %%F in (*.apk) do (
  set "APK_PATH=%%F"
  goto :found_apk
)

:found_apk
if "%APK_PATH%"=="" (
  echo Error: Signed APK not found!
  goto :cleanup_fail
)

if not exist export mkdir export
copy /Y "%APK_PATH%" "export\gammaglyph-signed-test.apk" >nul
echo.
echo Success! Signed APK written to: export\gammaglyph-signed-test.apk

del /F /Q "%KEYSTORE_FILE%" 2>nul
exit /b 0

:cleanup_fail
del /F /Q "%KEYSTORE_FILE%" 2>nul
exit /b 1
