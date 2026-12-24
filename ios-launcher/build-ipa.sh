#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "Installing xcodegen via Homebrew..."
  brew install xcodegen
fi

xcodegen generate

rm -rf build
mkdir -p build/Payload

xcodebuild \
  -project RyuLauncher.xcodeproj \
  -scheme RyuLauncher \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

cp -R "build/DerivedData/Build/Products/Release-iphoneos/RYU Launcher.app" "build/Payload/RYU Launcher.app"
cd build
zip -r -y ../RYU-Launcher.ipa Payload
cd ..
echo "Built: $(pwd)/RYU-Launcher.ipa"
