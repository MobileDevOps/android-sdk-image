#!/bin/bash
# Runs inside the image: checks the tools and builds the sample app from /src.
set -euo pipefail

uname -m
java -version
gradle --version
sdkmanager --list_installed
adb version
"$ANDROID_HOME/build-tools/37.0.0/aapt2" version

cp -r /src/. "$HOME/app"
cd "$HOME/app"
gradle --no-daemon assembleDebug assembleRelease "$@"
test -s app/build/outputs/apk/debug/app-debug.apk
test -s app/build/outputs/apk/release/app-release-unsigned.apk
"$ANDROID_HOME/build-tools/37.0.0/zipalign" -c 4 app/build/outputs/apk/debug/app-debug.apk
echo "Sample app built successfully"
