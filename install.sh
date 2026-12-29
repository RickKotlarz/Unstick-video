#!/bin/zsh
# Unstick Screenshot installer
# Compiles src/UnstickScreenshot.applescript into "Unstick Screenshot.app" in ~/Applications.
# https://github.com/RickKotlarz/Unstick-video

set -euo pipefail

APP_NAME="Unstick Screenshot"
APP_DIR="$HOME/Applications"
APP="$APP_DIR/$APP_NAME.app"
RAW_BASE="https://raw.githubusercontent.com/RickKotlarz/Unstick-video/main"

if [[ "$(uname)" != "Darwin" ]]; then
  echo "This installer only runs on macOS." >&2
  exit 1
fi

# Use the files next to this script if the repo was cloned. Otherwise download them.
SCRIPT_DIR="${0:A:h}"
SOURCE="$SCRIPT_DIR/src/UnstickScreenshot.applescript"
ICON="$SCRIPT_DIR/stick-icon.png"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

if [[ ! -f "$SOURCE" ]]; then
  SOURCE="$TMP_DIR/UnstickScreenshot.applescript"
  curl -fsSL "$RAW_BASE/src/UnstickScreenshot.applescript" -o "$SOURCE"
fi

if [[ ! -f "$ICON" ]]; then
  ICON="$TMP_DIR/stick-icon.png"
  if ! curl -fsSL "$RAW_BASE/stick-icon.png" -o "$ICON"; then
    echo "Could not download the icon. Continuing with the default icon."
    ICON=""
  fi
fi

echo "Building $APP_NAME.app in $APP_DIR ..."
mkdir -p "$APP_DIR"
rm -rf "$APP"
osacompile -o "$APP" "$SOURCE"

if [[ -n "$ICON" ]]; then
  sips -s format icns "$ICON" --out "$APP/Contents/Resources/applet.icns" >/dev/null
fi

# Re-sign locally so the app still opens after the icon change.
codesign --force --deep --sign - "$APP" 2>/dev/null
touch "$APP"

echo "Done. $APP_NAME.app is in $APP_DIR."
echo "Drag it to your Dock so it's easy to reach when the screen is dimmed."
open -R "$APP"
