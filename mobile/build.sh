#!/usr/bin/env bash
# Builds the Android app (APK) from the web app files. Run by GitHub Actions.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$ROOT/mobile/work"
rm -rf "$WORK" && mkdir -p "$WORK/www" && cd "$WORK"
npm init -y >/dev/null
npm i --silent @capacitor/core@6 @capacitor/cli@6 @capacitor/android@6 @capacitor/filesystem@6 @capacitor/share@6
cp "$ROOT/index.html" www/
cp -r "$ROOT/vendor" "$ROOT/icons" "$ROOT/manifest.webmanifest" www/
cat > capacitor.config.json <<'JSON'
{"appId":"com.almadina.workshop","appName":"Al-Madina","webDir":"www","server":{"androidScheme":"https"},"android":{"allowMixedContent":false}}
JSON
npx cap add android
npx cap sync android
# app icon (logo) in every size
RES=android/app/src/main/res
for d in mdpi:48:108 hdpi:72:162 xhdpi:96:216 xxhdpi:144:324 xxxhdpi:192:432; do
  IFS=: read name small big <<<"$d"
  convert "$ROOT/icons/icon-512.png" -resize ${small}x${small} "$RES/mipmap-$name/ic_launcher.png"
  convert "$ROOT/icons/icon-512.png" -resize ${small}x${small} "$RES/mipmap-$name/ic_launcher_round.png"
  convert "$ROOT/icons/icon-512-maskable.png" -resize ${big}x${big} "$RES/mipmap-$name/ic_launcher_foreground.png"
done
mkdir -p "$RES/values"
cat > "$RES/values/ic_launcher_background.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<resources><color name="ic_launcher_background">#FBF8F2</color></resources>
XML
# signing key: use the saved one (GitHub secrets) if present, otherwise make a new one for this build
KS="$WORK/almadina.p12"
if [ -n "${ANDROID_KEYSTORE_B64:-}" ]; then
  echo "$ANDROID_KEYSTORE_B64" | base64 -d > "$KS"; KPASS="${ANDROID_KEYSTORE_PASS:?}"
else
  KPASS="$(openssl rand -hex 12)"
  keytool -genkeypair -keystore "$KS" -storetype PKCS12 -storepass "$KPASS" -keypass "$KPASS" -alias almadina -keyalg RSA -keysize 2048 -validity 36500 -dname "CN=Al-Madina Workshop, O=Al-Madina Electroplating, C=PK"
fi
cat >> android/app/build.gradle <<GRADLE

android {
    signingConfigs {
        debug {
            storeFile file("$KS")
            storePassword "$KPASS"
            keyAlias "almadina"
            keyPassword "$KPASS"
            storeType "pkcs12"
        }
    }
}
GRADLE
cd android
chmod +x gradlew
./gradlew --no-daemon assembleDebug
mkdir -p "$ROOT/mobile/out"
cp app/build/outputs/apk/debug/app-debug.apk "$ROOT/mobile/out/AlMadina.apk"
ls -la "$ROOT/mobile/out"
