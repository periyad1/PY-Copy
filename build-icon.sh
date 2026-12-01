#!/bin/bash
set -euo pipefail

# Regenerasi AppIcon.icns native di macOS dari iconset (opsional).
# Berguna kalau kamu mengubah PNG di Resources/AppIcon.iconset/.
# Butuh Xcode Command Line Tools (iconutil).

iconutil -c icns Resources/AppIcon.iconset -o Resources/AppIcon.icns
echo "Resources/AppIcon.icns diperbarui."
