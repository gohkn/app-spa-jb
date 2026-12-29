#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if ! command -v flutter >/dev/null 2>&1 && [ -d /opt/flutter/bin ]; then
  export PATH="/opt/flutter/bin:$PATH"
fi

if ! command -v flutter >/dev/null 2>&1; then
  echo "Error: Flutter SDK not found on PATH. Install Flutter first: https://docs.flutter.dev/get-started/install" >&2
  exit 1
fi

flutter --version
flutter pub get

if [ "${1:-}" != "--ci" ] && [ ! -f config/dart_defines.json ] && [ -f config/dart_defines.example.json ]; then
  cp config/dart_defines.example.json config/dart_defines.json
  echo "Created config/dart_defines.json (git-ignored). Add GOOGLE_PLACES_API_KEY there if needed."
fi

if [ "${1:-}" = "--verify" ]; then
  dart format --output=none --set-exit-if-changed lib test
  flutter analyze
  flutter test
fi

echo "Setup complete for JB SPALAH."
