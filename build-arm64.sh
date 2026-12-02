#!/bin/bash
#
# Build Spectacle as an Apple Silicon (arm64) only macOS app.
#
# Usage:
#   ./build-arm64.sh                 # build, ad-hoc-independent signing with the identity below
#   CODE_SIGN_IDENTITY="-" ./build-arm64.sh   # ad-hoc signing (no certificate required)
#
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
IDENTITY="${CODE_SIGN_IDENTITY:-Apple Development: dancingka@gmail.com (K25LPJ4787)}"
BUILD_DIR="$PROJECT_DIR/build"

echo "==> Building Spectacle (arm64, Release)"
xcodebuild \
  -project "$PROJECT_DIR/Spectacle.xcodeproj" \
  -target Spectacle \
  -configuration Release \
  ARCHS=arm64 \
  ONLY_ACTIVE_ARCH=NO \
  MACOSX_DEPLOYMENT_TARGET=12.0 \
  CODE_SIGNING_ALLOWED=NO \
  SYMROOT="$BUILD_DIR" \
  build

APP="$BUILD_DIR/Release/Spectacle.app"

echo "==> Signing with: $IDENTITY"
codesign --force --timestamp=none --options runtime --sign "$IDENTITY" "$APP"
codesign --verify --deep --strict "$APP"

echo "==> Result"
file "$APP/Contents/MacOS/Spectacle"
codesign -dv --verbose=2 "$APP" 2>&1 | grep -E "Identifier|Authority=Apple Development|Format"

echo
echo "Done: $APP"
echo "Install with:"
echo "  sudo ditto \"$APP\" /Applications/Spectacle.app"
