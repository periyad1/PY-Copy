#!/bin/bash
set -euo pipefail

# PY-Copy — build universal (.app) tanpa Xcode.
# Jalankan di macOS dengan Swift toolchain (Command Line Tools / Xcode toolchain).

APP_NAME="PY-Copy"
APP_BUNDLE="$APP_NAME.app"

echo "==> Build universal release (arm64 + x86_64)..."
swift build -c release --arch arm64 --arch x86_64

BIN_DIR="$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)"
BIN_PATH="$BIN_DIR/$APP_NAME"

echo "==> Rakit $APP_BUNDLE ..."
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"
cp "$BIN_PATH" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"
cp Info.plist "$APP_BUNDLE/Contents/Info.plist"
chmod +x "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

# Ikon aplikasi + aset About (QRIS)
if [ -f Resources/AppIcon.icns ]; then
    cp Resources/AppIcon.icns "$APP_BUNDLE/Contents/Resources/AppIcon.icns"
fi
if [ -f Resources/qris-pycopy.png ]; then
    cp Resources/qris-pycopy.png "$APP_BUNDLE/Contents/Resources/qris-pycopy.png"
fi

echo "==> Verifikasi arsitektur:"
lipo -info "$APP_BUNDLE/Contents/MacOS/$APP_NAME" || true

# Codesign — ad-hoc ("-") supaya app jalan mulus (penting di Apple Silicon).
# Ganti "-" dengan nama sertifikat lokalmu, mis. "PY-Sys Local", jika ada.
SIGN_IDENTITY="${SIGN_IDENTITY:--}"
echo "==> Codesign ($SIGN_IDENTITY)..."
codesign --force --deep --sign "$SIGN_IDENTITY" "$APP_BUNDLE" 2>/dev/null \
    && echo "   signed." || echo "   codesign dilewati (tidak fatal)."

echo ""
echo "==> Selesai: $APP_BUNDLE"
echo "    Pertama kali buka: klik kanan $APP_BUNDLE → Open (karena belum di-notarize)."
echo "    Atau dari terminal: open \"$APP_BUNDLE\""
