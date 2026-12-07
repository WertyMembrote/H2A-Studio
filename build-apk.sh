#!/usr/bin/env bash
set -e
BUILD_TOOLS=$(ls -d "$ANDROID_HOME"/build-tools/34.* | tail -n 1)
PLATFORM="$ANDROID_HOME/platforms/android-34/android.jar"
mkdir -p build/gen build/obj build/res build/apk
"$BUILD_TOOLS/aapt2" compile --dir app/src/main/res -o build/res/res.zip
"$BUILD_TOOLS/aapt2" link -o build/apk/unsigned.apk -I "$PLATFORM" --manifest app/src/main/AndroidManifest.xml -A app/src/main/assets --java build/gen build/res/res.zip
javac -source 11 -target 11 -bootclasspath "$PLATFORM" -cp "$PLATFORM" -d build/obj app/src/main/java/com/jorous/h2astudio/MainActivity.java build/gen/com/jorous/h2astudio/R.java
"$BUILD_TOOLS/d8" --lib "$PLATFORM" --output build/apk build/obj/com/jorous/h2astudio/*.class
(cd build/apk && zip -u unsigned.apk classes.dex)
"$BUILD_TOOLS/zipalign" -f -p 4 build/apk/unsigned.apk build/apk/aligned.apk
keytool -genkeypair -v -keystore build/apk/debug.keystore -storepass android -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=HTML2APK,O=Android,C=US"
"$BUILD_TOOLS/apksigner" sign --ks build/apk/debug.keystore --ks-pass pass:android --key-pass pass:android --out "h2a-studio-v1.0.0-signed.apk" build/apk/aligned.apk
echo "SUCCESS! Installable APK created: h2a-studio-v1.0.0-signed.apk"
