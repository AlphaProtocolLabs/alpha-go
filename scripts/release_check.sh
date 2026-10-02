#!/usr/bin/env bash
# Run on the release APKs before publishing. Fails loudly instead of shipping a broken build
# (app audit C1: 1.5.0 and 1.6.0 shipped without the Bitcoin library and nobody noticed).
set -euo pipefail
cd "$(dirname "$0")/.."
APKS=(build/app/outputs/flutter-apk/app-arm64-v8a-release.apk build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk)
BT="${ANDROID_HOME:-$HOME/development/android-sdk}/build-tools/35.0.0"
want_version=$(grep '^version:' pubspec.yaml | sed 's/version: *//; s/+.*//')
const_version=$(grep "appVersion = " lib/models/const_model.dart | sed "s/.*'\(.*\)'.*/\1/")
[ "$want_version" = "$const_version" ] || { echo "FAIL pubspec $want_version != Constants.appVersion $const_version"; exit 1; }
btc=$(grep -s '^BITCOIN_WALLET=' .env | cut -d= -f2 || true)
# Only public values may live in .env: it is bundled into the APK (audit L5).
bad=$(grep -v -E '^(MAPBOX_TOKEN|MAPBOX_STYLE_URL|ORDISCAN_API_KEY|API_BASE|BITCOIN_WALLET)=|^\s*$|^#' .env || true)
[ -z "$bad" ] || { echo "FAIL .env has keys that would ship to every user: $(echo "$bad" | cut -d= -f1 | tr '\n' ' ')"; exit 1; }
for apk in "${APKS[@]}"; do
  [ -f "$apk" ] || { echo "FAIL missing $apk"; exit 1; }
  dn=$("$BT/apksigner" verify --print-certs "$apk" | grep 'certificate DN' | head -1)
  [[ "$dn" == *"CN=Alpha Protocol, O=Alpha Protocol Labs"* ]] || { echo "FAIL $apk not signed with the release key: $dn"; exit 1; }
  ver=$("$BT/aapt2" dump badging "$apk" 2>/dev/null | grep -o "versionName='[^']*'" | cut -d"'" -f2)
  [ "$ver" = "$want_version" ] || { echo "FAIL $apk versionName $ver != $want_version"; exit 1; }
  if [ "$btc" = "on" ]; then
    unzip -l "$apk" | grep -q 'lib/.*/libbdk_flutter.so' || { echo "FAIL $apk: BITCOIN_WALLET=on but libbdk_flutter.so is missing"; exit 1; }
  fi
  echo "ok  $apk  $ver  $(sha256sum "$apk" | cut -c1-16)…"
done
echo "Release checks passed. Still needed: install on a phone, create an account, kill the app, relaunch, unlock."
