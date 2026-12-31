#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
out="$PWD/build"
mkdir -p "$out"
work="$(mktemp -d "$out/compile.XXXXXX")"
trap 'rm -rf "$work"' EXIT
xcodebuild -version
plutil -lint App/Info.plist
xcodebuild -project RiseDisplay.xcodeproj -target RiseDisplay \
  -sdk iphoneos -configuration Release ARCHS=arm64 ONLY_ACTIVE_ARCH=NO \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  CONFIGURATION_BUILD_DIR="$work/Payload" OBJROOT="$work/obj" SYMROOT="$work/products" build
app="$work/Payload/RiseDisplay.app"
plutil -lint "$app/Info.plist"
test "$(plutil -extract CFBundleDisplayName raw "$app/Info.plist")" = RiseDisplay
test -s "$app/Assets.car"
test -x "$app/RiseDisplay"
xcrun lipo -verify_arch arm64 "$app/RiseDisplay"
(cd "$work" && /usr/bin/zip -qr RiseDisplay.ipa Payload/RiseDisplay.app)
unzip -tq "$work/RiseDisplay.ipa"
mv "$work/RiseDisplay.ipa" "$out/RiseDisplay.ipa"
shasum -a 256 "$out/RiseDisplay.ipa"
