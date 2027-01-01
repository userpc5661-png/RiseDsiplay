#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
src="$root/upstream"
out="$root/build"
mkdir -p "$out"
bash "$root/scripts/prepare-source.sh" "$src"
xcodebuild -project "$src/Erosion.xcodeproj" -scheme Erosion \
  -configuration Release -destination 'generic/platform=iOS' \
  -derivedDataPath "$out/DerivedData" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  IPHONEOS_DEPLOYMENT_TARGET=26.0 \
  INFOPLIST_KEY_CFBundleDisplayName=RiseDisplay \
  ASSETCATALOG_COMPILER_APPICON_NAME=RiseDisplay build
app="$out/DerivedData/Build/Products/Release-iphoneos/Erosion.app"
test -d "$app"
plutil -lint "$app/Info.plist"
test "$(plutil -extract CFBundleDisplayName raw "$app/Info.plist")" = RiseDisplay
test "$(plutil -extract MinimumOSVersion raw "$app/Info.plist")" = 26.0
test -s "$app/Assets.car"
test -x "$app/Erosion"
xcrun lipo "$app/Erosion" -verify_arch arm64
mkdir -p "$out/Payload"
ditto "$app" "$out/Payload/Erosion.app"
(cd "$out" && /usr/bin/zip -qr RiseDisplay-unsigned.ipa Payload)
unzip -tq "$out/RiseDisplay-unsigned.ipa"
