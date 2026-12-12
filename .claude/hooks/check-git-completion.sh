#!/usr/bin/env bash
set -u

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
SCRIPT="$PROJECT_DIR/scripts/ai/check-git-completion.sh"

if [ -f "$SCRIPT" ]; then
  bash "$SCRIPT"
else
  echo "Git completion hook blocked: $SCRIPT was not found." >&2
  exit 2
fi
