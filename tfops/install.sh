#!/usr/bin/env bash
set -e

# Install tfops CLI
# Usage: ./install.sh

INSTALL_BIN="$HOME/.local/bin"
INSTALL_SHARE="$HOME/.local/share/tfops"

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_BIN="$SOURCE_DIR/bin/tfops"
SOURCE_LIB="$SOURCE_DIR/lib"

# 1. Prepare directories
if [ ! -d "$INSTALL_BIN" ]; then
    echo "Creating bin directory: $INSTALL_BIN"
    mkdir -p "$INSTALL_BIN"
fi

if [ ! -d "$INSTALL_SHARE" ]; then
    echo "Creating share directory: $INSTALL_SHARE"
    mkdir -p "$INSTALL_SHARE"
fi

# 2. Copy libraries first
echo "Installing libraries to $INSTALL_SHARE..."
rm -rf "$INSTALL_SHARE/lib" # Clean old libs
cp -r "$SOURCE_LIB" "$INSTALL_SHARE/"

# 3. Copy binary
echo "Installing tfops binary to $INSTALL_BIN..."
rm -f "$INSTALL_BIN/tfops"
cp "$SOURCE_BIN" "$INSTALL_BIN/tfops"
chmod +x "$INSTALL_BIN/tfops"

echo "✅ Installed successfully!"
echo "   Binary: $INSTALL_BIN/tfops"
echo "   Libs:   $INSTALL_SHARE/lib"
echo ""
echo "Ensure $INSTALL_DIR is in your PATH."
echo "You can now run: tfops clean"
