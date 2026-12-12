#!/usr/bin/env bash
# PreToolUse 检查（Claude Code）：只读本地状态，不联网，保证每次编辑前开销可忽略。
set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/lib/git-state.sh"

ROOT="$(ai_git_repo_root)" || exit 0
cd "$ROOT" || exit 0

echo "Git ready-to-edit check passed (branch: $(ai_current_branch)). If another agent has uncommitted changes in the file you are editing, re-read it first; see AGENTS.md multi-agent rules."
