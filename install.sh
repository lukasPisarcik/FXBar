#!/bin/bash
# FXBar Install Script
# Builds a Release version and copies it to /Applications

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="FXBar"
INSTALL_DIR="/Applications"
BUILD_DIR="$SCRIPT_DIR/build"

echo "🔨 Building $APP_NAME (Release)..."
xcodebuild \
    -project "$SCRIPT_DIR/$APP_NAME.xcodeproj" \
    -scheme "$APP_NAME" \
    -configuration Release \
    -derivedDataPath "$BUILD_DIR" \
    -destination 'platform=macOS' \
    build \
    2>&1 | tail -5

# Find the built .app
APP_PATH=$(find "$BUILD_DIR" -name "$APP_NAME.app" -type d | head -1)

if [ -z "$APP_PATH" ]; then
    echo "❌ Build failed — $APP_NAME.app not found"
    exit 1
fi

echo "📦 Installing to $INSTALL_DIR/$APP_NAME.app..."

# Remove old version if exists
if [ -d "$INSTALL_DIR/$APP_NAME.app" ]; then
    echo "   Removing previous version..."
    rm -rf "$INSTALL_DIR/$APP_NAME.app"
fi

cp -R "$APP_PATH" "$INSTALL_DIR/$APP_NAME.app"

echo "🧹 Cleaning build folder..."
rm -rf "$BUILD_DIR"

echo ""
echo "✅ $APP_NAME installed to $INSTALL_DIR/$APP_NAME.app"
echo ""
echo "To launch:  open /Applications/$APP_NAME.app"
echo "To remove:  rm -rf /Applications/$APP_NAME.app"
echo ""
echo "The app will appear as a \$ icon in your menu bar."
echo "Press ⌘⇧X from anywhere to toggle it."
