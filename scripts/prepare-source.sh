#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
src="${1:-$root/upstream}"
expected=e7cc5347ce0fd1f5592213a76f6fac150226b1d0
test "$(git -C "$src" rev-parse HEAD)" = "$expected"
test "$(git -C "$src" hash-object Erosion/Tweaks/TweaksView.swift)" = cd2ead28a61cbaba2313c5b79c45ccffa3df3d7e
git -C "$src" apply --check "$root/patches/resolution-ipados.patch"
git -C "$src" apply "$root/patches/resolution-ipados.patch"
cmp "$src/Erosion/Tweaks/TweaksView.swift" "$root/patches/TweaksView.swift"
cp -R "$root/Branding/RiseDisplay.xcassets" "$src/Erosion/"
