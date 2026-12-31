#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if command -v uv >/dev/null 2>&1; then
  RUNNER=(uv run _bmad/method/scripts/tickets.py --project-root .)
else
  RUNNER=(python3 _bmad/method/scripts/tickets.py --project-root .)
fi

FAILED=0
COUNT=0

for dir in _bmad-output/epic-*; do
  [ -d "$dir" ] || continue
  epic="$(basename "$dir")"
  COUNT=$((COUNT + 1))
  output="$("${RUNNER[@]}" trace "$epic" 2>&1)" || {
    echo "FAIL: $epic trace exited non-zero"
    echo "$output"
    FAILED=1
    continue
  }
  if echo "$output" | grep -q '"clean": true'; then
    echo "OK:   $epic"
  else
    echo "FAIL: $epic is not clean"
    echo "$output"
    FAILED=1
  fi
done

echo "Checked $COUNT BMAD epics."
exit "$FAILED"
