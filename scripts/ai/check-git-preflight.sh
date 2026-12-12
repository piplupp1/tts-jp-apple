#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/lib/git-state.sh"

ROOT="$(ai_git_repo_root)" || {
  echo "Git preflight: not inside a git repository."
  exit 0
}

cd "$ROOT" || exit 0

branch="$(ai_current_branch)"
status_short="$(git status --short 2>/dev/null || true)"
remote_status="not checked"
base_status="unknown"

if ai_has_origin_remote; then
  if ai_fetch_origin_base; then
    if ai_has_origin_base; then
      remote_status="origin/$AI_BASE_BRANCH fetched"

      if git merge-base --is-ancestor origin/$AI_BASE_BRANCH HEAD 2>/dev/null; then
        base_status="current branch contains latest origin/$AI_BASE_BRANCH"
      else
        base_status="current branch may not include latest origin/$AI_BASE_BRANCH"
      fi
    fi
  else
    remote_status="could not fetch origin/$AI_BASE_BRANCH"
  fi
fi

cat <<EOF
Git preflight check:
- branch: ${branch:-unknown}
- remote: ${remote_status}
- base status: ${base_status}
EOF

if [ -n "$status_short" ]; then
  echo "- working tree: has local changes"
else
  echo "- working tree: clean"
fi

echo "Before editing: bash scripts/ai/agent-claim.sh status  (see AGENTS.md multi-agent rules)."
