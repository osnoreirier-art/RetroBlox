#!/bin/sh
# Packs index.html into RetroBlox.apk using the Android SDK that GitHub's build machines already have.
set -eu
cd "$(dirname "$0")/.."
tools="$ANDROID_HOME/build-tools/$(ls "$ANDROID_HOME/build-tools" | sort -V | tail -1)"
jar="$ANDROID_HOME/platforms/$(ls "$ANDROID_HOME/platforms" | grep -E '^android-[0-9]+$' | sort -V | tail -1)/android.jar"
out=$(mktemp -d)
mkdir -p "$out/assets" "$out/classes" "$out/dex"
cp index.html "$out/assets/"
"$tools/aapt2" compile --dir android/res -o "$out/res.zip"
"$tools/aapt2" link -I "$jar" --manifest android/AndroidManifest.xml --min-sdk-version 24 --target-sdk-version 34 \
  --version-code "${VERSION:-1}" --version-name "1.${VERSION:-1}" -A "$out/assets" -o "$out/base.apk" "$out/res.zip"
javac --release 11 -classpath "$jar" -d "$out/classes" android/src/com/retroblox/game/*.java
"$tools/d8" --lib "$jar" --min-api 24 --output "$out/dex" $(find "$out/classes" -name '*.class')
zip -qj "$out/base.apk" "$out/dex/classes.dex"
"$tools/zipalign" -f 4 "$out/base.apk" "$out/aligned.apk"
# a fresh signing key each build: nothing secret is kept in this public repository
keytool -genkeypair -keystore "$out/key.jks" -storepass android -keypass android -alias app \
  -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=RetroBlox"
"$tools/apksigner" sign --ks "$out/key.jks" --ks-pass pass:android --key-pass pass:android --out RetroBlox.apk "$out/aligned.apk"
"$tools/apksigner" verify RetroBlox.apk
