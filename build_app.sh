#!/bin/bash
set -e

# -------------------------------------------------
# Build SubnetCalc.app
# -------------------------------------------------
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_NAME="SubnetCalc"
APP_DIR="$REPO/.build/out/Products/Debug/$APP_NAME.app"
CONTENTS="$APP_DIR/Contents"

# -------------------------------------------------
# Step 1: Build the app
# -------------------------------------------------
echo "==> Building SubnetCalc.app..."
# Use SwiftPM build (requires Xcode Command Line Tools)
SWIFT_BIN=$(xcrun -find swift)
$SWIFT_BIN build --product $APP_NAME --configuration debug --show-bin-path 2>&1 | tail -n 20

# -------------------------------------------------
# Step 2: Copy resources (Localizable.strings, SwiftPM bundle, Icons)
# -------------------------------------------------
echo "==> Copying resources..."
# Copy Localizable files
for lproj in "en" "it"; do
    src="$REPO/Sources/SubnetCalc/Resources/${lproj}.lproj/Localizable.strings"
    dst="$CONTENTS/Resources/${lproj}.lproj/Localizable.strings"
    cp "$src" "$dst"
    chmod 644 "$dst"
done

# Copy SwiftPM bundle (if any)
if [ -d "$REPO/.swiftpm" ]; then
    cp -R "$REPO/.swiftpm" "$CONTENTS/Resources/"
fi

# Copy Icons (for Sidebar)
if [ -d "$REPO/Sources/SubnetCalc/Views/Sidebar/" ]; then
    cp -R "$REPO/Sources/SubnetCalc/Views/Sidebar/" "$CONTENTS/Resources/"
fi

# -------------------------------------------------
# Step 3: Create Info.plist
# -------------------------------------------------
echo "==> Creating Info.plist..."
cat << 'EOF' > "$CONTENTS/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>it</string>
    <key>CFBundleLocalizations</key>
    <array>
        <string>it</string>
        <string>en</string>
    </array>
    <key>CFBundleDisplayName</key>
    <string>SubnetCalc</string>
    <key>CFBundleExecutable</key>
    <string>SubnetCalc</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIconName</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.budnull.SubnetCalc</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>SubnetCalc</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.2</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
EOF

# -------------------------------------------------
# Step 4: Auto-unblock script (for ad-hoc distribution)
# -------------------------------------------------
echo "==> Adding auto-unblock script..."
UNBLOCK_SCRIPT="$CONTENTS/Resources/unblock.sh"
cat << 'EOF' > "$UNBLOCK_SCRIPT"
#!/bin/bash
# unblock.sh — Remove macOS quarantine from SubnetCalc
# Usage: double-click, or run from terminal: bash unblock.sh

set -e

APP_NAME="SubnetCalc.app"

# Search in common locations
SEARCH_PATHS=(
    "/Applications/$APP_NAME"
    "$HOME/Applications/$APP_NAME"
    "$(dirname "$0")/$APP_NAME"
)

APP_PATH=""
for p in "${SEARCH_PATHS[@]}"; do
    if [ -d "$p" ]; then
        APP_PATH="$p"
        break
    fi
done

if [ -z "$APP_PATH" ]; then
    echo "✗ $APP_NAME non trovato."
    echo "  Trascinalo in /Applications (o ~/Applications) e rilancia questo script."
    exit 1
fi

echo "==> Rimozione quarantena da: $APP_PATH"
xattr -rd com.apple.quarantine "$APP_PATH" 2>/dev/null || true

echo "✓ $APP_NAME sbloccato. Apertura..."
open "$APP_PATH"
EOF
chmod +x "$UNBLOCK_SCRIPT"

# -------------------------------------------------
# Step 5: Ad-hoc signing (for now)
# -------------------------------------------------
echo "==> Ad-hoc signing SubnetCalc.app..."
codesign --force --sign - "$APP_DIR"

# -------------------------------------------------
# Step 6: Create DMG (without /Applications symlink for simplicity)
# -------------------------------------------------
echo "==> Creating DMG..."
DMG_NAME="SubnetCalc 1.0.2.dmg"
rm -f "$DMG_NAME"
hdiutil create \
    -volname "SubnetCalc" \
    -srcfolder "$APP_DIR" \
    -format UDZO \
    -ov \
    "$DMG_NAME"

echo "==> Done: $DMG_NAME created"
