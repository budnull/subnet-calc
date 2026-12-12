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
