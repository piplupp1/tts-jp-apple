#!/usr/bin/env bash
set -u

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
SCRIPT="$PROJECT_DIR/scripts/ai/check-git-preflight.sh"

if [ -f "$SCRIPT" ]; then
  bash "$SCRIPT" || true
else
  echo "Git preflight note: $SCRIPT was not found."
fi
