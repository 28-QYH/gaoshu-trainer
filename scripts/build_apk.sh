#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BT="$ROOT/build/android-14"
D8BT="$ROOT/build/android-16"
PLATFORM="$ROOT/build/android-34-ext12/android.jar"
JDK="$ROOT/build/jdk-21.0.13.1+2"
OUT="$ROOT/build/out"
FINAL="$ROOT/build/GaoshuTrainer-v1.0.apk"

export JAVA_HOME="$JDK"
export PATH="$JDK/bin:$PATH"

rm -rf "$OUT"
mkdir -p "$OUT/classes" "$OUT/dex"

echo "[1/6] aapt2 compile"
"$BT/aapt2.exe" compile --dir "$ROOT/app/res" -o "$OUT/res.zip"

echo "[2/6] aapt2 link"
"$BT/aapt2.exe" link \
  -o "$OUT/base.apk" \
  -I "$PLATFORM" \
  --manifest "$ROOT/app/AndroidManifest.xml" \
  --min-sdk-version 24 \
  --target-sdk-version 34 \
  --version-code 1 \
  --version-name 1.0 \
  "$OUT/res.zip"

echo "[3/6] javac"
find "$ROOT/app/src" -name '*.java' | while read -r f; do cygpath -w "$f"; done > "$OUT/sources.txt"
"$JDK/bin/javac" --release 8 -encoding UTF-8 -classpath "$PLATFORM" \
  -d "$OUT/classes" @"$OUT/sources.txt"

echo "[4/6] dex"
find "$OUT/classes" -name '*.class' | while read -r f; do cygpath -w "$f"; done > "$OUT/classes.txt"
"$JDK/bin/java" -cp "$D8BT/lib/d8.jar" com.android.tools.r8.D8 \
  --lib "$PLATFORM" --min-api 24 --release \
  --output "$OUT/dex" @"$OUT/classes.txt"

echo "[5/6] attach dex + zipalign"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$ROOT/scripts/attach_dex.ps1")" \
  -Apk "$(cygpath -w "$OUT/base.apk")" -Dex "$(cygpath -w "$OUT/dex/classes.dex")" \
  -Html "$(cygpath -w "$ROOT/app/assets/www/index.html")"
"$BT/zipalign.exe" -f -p 4 "$OUT/base.apk" "$OUT/aligned.apk"

echo "[6/6] sign"
if [ ! -f "$ROOT/build/keystore.jks" ]; then
  "$JDK/bin/keytool" -genkeypair -noprompt \
    -keystore "$ROOT/build/keystore.jks" -alias gaoshu \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass gaoshu2026 -keypass gaoshu2026 \
    -dname "CN=Gaoshu Trainer, O=Study, C=CN"
fi

"$JDK/bin/java" -cp "$BT/lib/apksigner.jar" com.android.apksigner.ApkSignerTool sign \
  --ks "$ROOT/build/keystore.jks" --ks-key-alias gaoshu \
  --ks-pass pass:gaoshu2026 --key-pass pass:gaoshu2026 \
  --out "$FINAL" "$OUT/aligned.apk"

"$JDK/bin/java" -cp "$BT/lib/apksigner.jar" com.android.apksigner.ApkSignerTool verify --print-certs "$FINAL"

echo "==== built: $FINAL"
ls -lh "$FINAL"