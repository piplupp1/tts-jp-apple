#!/usr/bin/env bash
# agent-claim.sh — 多智能体在同一个 dev 工作区并行时，登记"我正在改哪个区域"，
# 部署前检查同区域是否还有别的智能体没改完。纯本地文件，不碰 git 历史。
#
# 用法:
#   bash scripts/ai/agent-claim.sh claim   <area> <label> [说明]   # 开始改某区域（重复执行 = 续期）
#   bash scripts/ai/agent-claim.sh release <area> <label>          # 该区域改完（已提交或已放弃）
#   bash scripts/ai/agent-claim.sh check   <area> [label]          # 部署前：同区域有别人在改则 exit 3
#   bash scripts/ai/agent-claim.sh status                          # 列出所有未过期的登记
#
# area:  见 AREAS（由 bootstrap 写入，也可用环境变量 AGENT_CLAIM_AREAS 覆盖）
# label: 本次任务的短名（如 login-stall），同一任务前后保持一致；check 时传自己的 label 以排除自己。
# 登记存放在 git 公共目录（所有 worktree 共享，不进工作区、不进提交）。
# 超过 AGENT_CLAIM_TTL_MIN 分钟（默认 45）未续期的登记视为过期，自动忽略。
set -u

AREAS="${AGENT_CLAIM_AREAS:-server scripts docs infra}"
TTL_MIN="${AGENT_CLAIM_TTL_MIN:-45}"

common_dir="$(git rev-parse --git-common-dir 2>/dev/null)" || {
  echo "agent-claim: not inside a git repository." >&2
  exit 0
}
CLAIM_DIR="$(cd "$common_dir" && pwd)/agent-claims"
mkdir -p "$CLAIM_DIR"

usage() { sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }

valid_area() {
  case " $AREAS " in *" $1 "*) return 0 ;; esac
  echo "agent-claim: unknown area '$1' (use one of: $AREAS)" >&2
  exit 2
}

safe_label() { printf '%s' "$1" | tr -c 'A-Za-z0-9._-' '-'; }

# 打印 "<area>\t<label>\t<分钟前>\t<说明>"，跳过过期项。
list_live() {
  local now f base area label age note
  now="$(date +%s)"
  for f in "$CLAIM_DIR"/*.claim; do
    [ -f "$f" ] || continue
    base="$(basename "$f" .claim)"
    area="${base%%__*}"
    label="${base#*__}"
    age=$(( (now - $(stat -c %Y "$f" 2>/dev/null || stat -f %m "$f")) / 60 ))
    [ "$age" -ge "$TTL_MIN" ] && continue
    note="$(head -c 200 "$f" | tr '\n' ' ')"
    printf '%s\t%s\t%s\t%s\n' "$area" "$label" "$age" "$note"
  done
}

cmd="${1:-}"; shift || true
case "$cmd" in
  claim)
    [ $# -ge 2 ] || usage
    valid_area "$1"
    area="$1"; label="$(safe_label "$2")"; shift 2
    printf '%s\n' "${*:-}" > "$CLAIM_DIR/${area}__$label.claim"
    echo "claimed: $area / $label"
    ;;
  release)
    [ $# -ge 2 ] || usage
    valid_area "$1"
    label="$(safe_label "$2")"
    rm -f "$CLAIM_DIR/$1__$label.claim"
    echo "released: $1 / $label"
    ;;
  check)
    [ $# -ge 1 ] || usage
    valid_area "$1"
    me="$(safe_label "${2:-}")"
    others="$(list_live | awk -F'\t' -v a="$1" -v me="$me" '$1 == a && $2 != me')"
    if [ -n "$others" ]; then
      echo "agent-claim: 区域 '$1' 还有其他智能体没改完，先不要部署：" >&2
      printf '%s\n' "$others" | awk -F'\t' '{ printf "  - %s（%s 分钟前续期）%s\n", $2, $3, $4 }' >&2
      echo "等对方 release 后再部署；用户明确要求时才跳过本检查。" >&2
      exit 3
    fi
    echo "agent-claim: 区域 '$1' 无他人在改，可以部署。"
    ;;
  status)
    out="$(list_live)"
    if [ -z "$out" ]; then echo "agent-claim: 当前没有登记。"; exit 0; fi
    printf '%s\n' "$out" | awk -F'\t' '{ printf "%-9s %-24s %3s 分钟前  %s\n", $1, $2, $3, $4 }'
    ;;
  *) usage ;;
esac
