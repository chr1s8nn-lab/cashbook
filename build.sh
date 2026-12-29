#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

# Set JAVA_HOME to a JDK 17 folder and ANDROID_HOME to your Android SDK folder.
# Example:
# export JAVA_HOME=/path/to/jdk17
# export ANDROID_HOME=/path/to/android-sdk
: "${JAVA_HOME:?Set JAVA_HOME to your JDK 17 folder}"
: "${ANDROID_HOME:?Set ANDROID_HOME to your Android SDK folder}"

BT="$ANDROID_HOME/build-tools/34.0.0"
ANDROID_JAR="$ANDROID_HOME/platforms/android-34/android.jar"
OUT="$PWD/Cashbook.apk"
mkdir -p build/classes build/dex

"$BT/aapt2" compile --dir res -o build/res.zip
"$BT/aapt2" link -o build/unsigned.apk \
  -I "$ANDROID_JAR" \
  --manifest AndroidManifest.xml \
  -A assets \
  build/res.zip

"$JAVA_HOME/bin/javac" -source 8 -target 8 \
  -classpath "$ANDROID_JAR" \
  -d build/classes \
  src/com/christeen/finance/MainActivity.java

"$BT/d8" --release --lib "$ANDROID_JAR" --output build/dex \
  build/classes/com/christeen/finance/MainActivity.class \
  'build/classes/com/christeen/finance/MainActivity$Bridge.class'

cp build/unsigned.apk build/with-dex.apk
(cd build/dex && zip -q ../with-dex.apk classes.dex)
"$BT/zipalign" -f -p 4 build/with-dex.apk build/aligned.apk

# A local signing key is created on first run. It is covered by .gitignore.
# Keep your own key safe and never commit it.
# Updates for your users must use the same key.
if [ ! -f release.keystore ]; then
  PASS=$(head -c 24 /dev/urandom | base64 | tr -d '/+=' | head -c 24)
  printf '%s' "$PASS" > keystore-password.txt
  chmod 600 keystore-password.txt
  "$JAVA_HOME/bin/keytool" -genkeypair -v \
    -keystore release.keystore -alias cashbook \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass "$PASS" -keypass "$PASS" \
    -dname "CN=Cashbook, O=Open Source, C=BH" >/dev/null
  chmod 600 release.keystore
fi
PASS=$(cat keystore-password.txt)
"$BT/apksigner" sign \
  --ks release.keystore --ks-key-alias cashbook \
  --ks-pass "pass:$PASS" --key-pass "pass:$PASS" \
  --out "$OUT" build/aligned.apk

"$BT/apksigner" verify --verbose "$OUT"
"$BT/aapt2" dump badging "$OUT"
ls -lh "$OUT"
