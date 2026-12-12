#!/usr/bin/env bash

ai_git_repo_root() {
  git rev-parse --show-toplevel 2>/dev/null
}

ai_current_branch() {
  git branch --show-current 2>/dev/null || true
}

ai_has_origin_remote() {
  git remote get-url origin >/dev/null 2>&1
}

# 日常开发分支；main 只记录已发布的提交。
AI_BASE_BRANCH="${AI_BASE_BRANCH:-dev}"

ai_fetch_origin_base() {
  git fetch --quiet origin "$AI_BASE_BRANCH" 2>/dev/null
}

ai_has_origin_base() {
  git rev-parse --verify "origin/$AI_BASE_BRANCH" >/dev/null 2>&1
}

ai_ahead_behind_origin_base() {
  git rev-list --left-right --count "HEAD...origin/$AI_BASE_BRANCH" 2>/dev/null || echo 'unknown unknown'
}

ai_is_positive_integer() {
  case "${1:-}" in
    ''|*[!0-9]*) return 1 ;;
    *) [ "$1" -gt 0 ] ;;
  esac
}
