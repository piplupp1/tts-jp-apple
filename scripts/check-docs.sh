#!/usr/bin/env bash
# check-docs.sh — 校验 docs/ 结构、索引与路由约定；无参数，失败时非零退出。
# 用法: bash scripts/check-docs.sh
set -u

failures=0
warnings=0

info() { printf '%s\n' "$1"; }
fail() { printf 'ERROR: %s\n' "$1" >&2; failures=$((failures + 1)); }
warn() { printf 'WARN: %s\n' "$1" >&2; warnings=$((warnings + 1)); }

doc_find() {
  find "$@" -name '*.md' -type f ! -path '*/tmp/*'
}

has_frontmatter_key() {
  local file="$1"
  local key="$2"
  awk '
    NR == 1 && $0 != "---" { exit 1 }
    NR > 1 && $0 == "---" { exit found ? 0 : 1 }
    NR > 1 && $0 ~ "^" key ":" { found = 1 }
  ' key="$key" "$file"
}

frontmatter_value() {
  local file="$1"
  local key="$2"
  awk '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { exit }
    NR > 1 && $0 ~ "^" key ":" {
      sub("^" key ":[[:space:]]*", "")
      print
      exit
    }
  ' key="$key" "$file"
}

require_key() {
  local file="$1"
  local key="$2"
  if ! has_frontmatter_key "$file" "$key"; then
    fail "$file missing frontmatter key: $key"
  fi
}

check_line_count() {
  local file="$1"
  local max_lines=200
  local lines
  lines=$(wc -l < "$file" | tr -d ' ')
  if [ "$lines" -gt "$max_lines" ]; then
    warn "$file has $lines lines; prefer splitting docs over $max_lines lines"
  fi
}

check_budget() {
  local file="$1"
  local max_kb="$2"
  local size
  [ -f "$file" ] || return 0
  size=$(wc -c < "$file" | tr -d ' ')
  if [ "$size" -gt $((max_kb * 1024)) ]; then
    warn "$file is $((size / 1024))KB; budget ${max_kb}KB (see docs/roles/doc-writer.md)"
  fi
}

check_dead_doc_refs() {
  local file="$1"
  local ref
  while IFS= read -r ref; do
    [ -f "$ref" ] || fail "$file references missing document: $ref"
  done < <(grep -oE '`docs/[A-Za-z0-9_./-]+\.md`' "$file" | tr -d '`' | sort -u)
}

check_no_placeholder_sections() {
  local file="$1"
  if grep -nE '^[[:space:]]*(- )?(None|N/A|TBD|TODO only placeholder)[[:space:]]*$' "$file" >/dev/null; then
    warn "$file contains placeholder-only content"
  fi
}

check_feature_doc() {
  local file="$1"
  require_key "$file" doc_type
  require_key "$file" domain
  require_key "$file" truth_mode
  require_key "$file" status

  local truth status
  truth=$(frontmatter_value "$file" truth_mode)
  status=$(frontmatter_value "$file" status)

  if [ "$truth" != "current-state" ]; then
    fail "$file must use truth_mode: current-state"
  fi

  case "$status" in
    implemented|implemented-with-gaps) ;;
    *) fail "$file must use status: implemented or implemented-with-gaps" ;;
  esac
}

check_planned_doc() {
  local file="$1"
  require_key "$file" truth_mode
  require_key "$file" status

  local truth status
  truth=$(frontmatter_value "$file" truth_mode)
  status=$(frontmatter_value "$file" status)

  if [ "$truth" != "planned-design" ]; then
    fail "$file must use truth_mode: planned-design"
  fi
  if [ "$status" != "planned" ]; then
    fail "$file must use status: planned"
  fi
}

check_role_doc() {
  local file="$1"
  for heading in 'Purpose' 'Read This When' 'Hard Rules' 'Do Not' 'Verification'; do
    if ! grep -Fx -e "# $heading" -e "## $heading" "$file" >/dev/null; then
      warn "$file missing role heading: $heading"
    fi
  done
}

while IFS= read -r file; do
  check_line_count "$file"
  check_no_placeholder_sections "$file"
done < <(doc_find docs ! -path 'docs/todo/*' ! -path 'docs/archive/*' | sort)

check_budget AGENTS.md 10
check_budget docs/README.md 6
check_budget docs/common/agent-facts.md 6
while IFS= read -r file; do
  case "$file" in
    */README.md) check_budget "$file" 12 ;;
    *) check_budget "$file" 24 ;;
  esac
done < <(doc_find docs/features docs/common | sort)

while IFS= read -r file; do
  check_dead_doc_refs "$file"
done < <({ printf '%s\n' AGENTS.md CLAUDE.md; doc_find docs/features docs/common docs/roles docs/runbooks; find docs/README.md docs/planned/README.md .agents/skills -maxdepth 2 -name '*.md' -type f; } | sort -u)

while IFS= read -r file; do
  check_feature_doc "$file"
done < <(doc_find docs/features ! -path 'docs/features/README.md' | sort)

if [ -d docs/planned ]; then
  while IFS= read -r file; do
    check_planned_doc "$file"
  done < <(doc_find docs/planned ! -path 'docs/planned/README.md' | sort)
fi

while IFS= read -r file; do
  check_role_doc "$file"
done < <(doc_find docs/roles ! -path 'docs/roles/README.md' | sort)

# bootstrap 留下的未填占位符（{{NAME}}）
while IFS= read -r hit; do
  fail "unfilled template placeholder: $hit"
done < <(grep -rnoE '\{\{[A-Z_]+\}\}' AGENTS.md CLAUDE.md docs .agents .claude scripts 2>/dev/null | grep -v '^scripts/check-docs.sh:')

info "Doc check finished: $failures error(s), $warnings warning(s)."

if [ "$failures" -gt 0 ]; then
  exit 1
fi
