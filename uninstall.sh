#!/bin/zsh
# Removes "Unstick Screenshot.app" from ~/Applications.

set -euo pipefail

APP="$HOME/Applications/Unstick Screenshot.app"

if [[ -d "$APP" ]]; then
  rm -rf "$APP"
  echo "Removed $APP."
  echo "If it's still in your Dock, right-click it and choose Options > Remove from Dock."
else
  echo "Unstick Screenshot.app is not installed in ~/Applications."
fi
