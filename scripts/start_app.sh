#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if ! command -v flutter >/dev/null 2>&1 && [ -d /opt/flutter/bin ]; then
  export PATH="/opt/flutter/bin:$PATH"
fi

flutter pub get

ARGS=()
if [ -f config/dart_defines.json ]; then
  ARGS+=(--dart-define-from-file=config/dart_defines.json)
elif [ -n "${GOOGLE_PLACES_API_KEY:-}" ]; then
  ARGS+=(--dart-define=GOOGLE_PLACES_API_KEY="$GOOGLE_PLACES_API_KEY")
fi

exec flutter run "${ARGS[@]}" "$@"
