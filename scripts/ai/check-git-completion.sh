#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
. "$SCRIPT_DIR/lib/git-state.sh"

ROOT="$(ai_git_repo_root)" || {
  echo "Not inside a git repository; skip completion check."
  exit 0
}

cd "$ROOT" || exit 0

# dev 模式：多个智能体共享同一工作区，别人的未提交改动是正常的，这里只提醒、不阻塞、不联网。
if [ "$(ai_current_branch)" = "$AI_BASE_BRANCH" ]; then
  changed="$(git status --short 2>/dev/null | wc -l | tr -d ' ')"
  echo "Git completion ($AI_BASE_BRANCH mode): ${changed} uncommitted path(s) in the shared tree."
  echo "Commit only your own files (git add <paths>), then release your area claim:"
  bash "$SCRIPT_DIR/agent-claim.sh" status
  exit 0
fi

status_short="$(git status --short 2>/dev/null || true)"
if [ -n "$status_short" ]; then
  echo "Git completion check blocked: working tree has uncommitted changes." >&2
  echo "Review, stage, and commit the changes before completion." >&2
  git status --short >&2 || true
  exit 2
fi

if ! ai_has_origin_remote; then
  echo "Git completion check blocked: remote 'origin' is not configured." >&2
  exit 2
fi

if ! ai_fetch_origin_base; then
  echo "Git completion check blocked: could not fetch origin/$AI_BASE_BRANCH." >&2
  echo "Run: git fetch origin $AI_BASE_BRANCH" >&2
  exit 2
fi

if ! ai_has_origin_base; then
  echo "Git completion check blocked: origin/$AI_BASE_BRANCH was not found after fetch." >&2
  exit 2
fi

branch="$(ai_current_branch)"

# If branch is already merged/pushed into origin/$AI_BASE_BRANCH, completion passes.
if git merge-base --is-ancestor "$branch" origin/$AI_BASE_BRANCH 2>/dev/null; then
  echo "Git completion check passed: branch '${branch:-unknown}' is already reachable from origin/$AI_BASE_BRANCH."
  exit 0
fi

# Otherwise allow completion if branch itself exists on remote.
if git ls-remote --exit-code --heads origin "$branch" >/dev/null 2>&1; then
  echo "Git completion check passed: branch '${branch:-unknown}' is pushed to remote and ready for merge or review."
  exit 0
fi

# Only block when work is neither merged nor pushed.
echo "Git completion check blocked: branch '${branch:-unknown}' is not yet merged to origin/$AI_BASE_BRANCH and not pushed to remote." >&2

echo "Push the branch or directly update remote $AI_BASE_BRANCH before completion." >&2

echo "Examples:" >&2

echo "  git push origin ${branch:-<branch>}" >&2

echo "  # or directly update remote $AI_BASE_BRANCH without touching local $AI_BASE_BRANCH" >&2

echo "  git fetch origin && git rebase origin/$AI_BASE_BRANCH && git push origin ${branch:-<branch>}:$AI_BASE_BRANCH" >&2

exit 2
