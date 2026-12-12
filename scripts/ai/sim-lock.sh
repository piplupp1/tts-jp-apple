#!/usr/bin/env bash
# sim-lock.sh — 多智能体共用模拟器 / 测试设备时排队：先来先用，用完交给下一个。
# 只锁"装 App / 拉起 / 截图 / 点按"这段；xcodebuild 用各自的 -derivedDataPath，不用拿锁。
#
# 用法:
#   bash scripts/ai/sim-lock.sh acquire <label> [说明]   # 排队拿锁；已持有 = 续期
#   bash scripts/ai/sim-lock.sh release <label>          # 截完图 / 测完立刻释放
#   bash scripts/ai/sim-lock.sh status                   # 看谁在用、谁在排队
#
# acquire 最多等 SIM_LOCK_WAIT_SEC 秒（默认 100，留在工具默认 2 分钟超时内）：
#   exit 0 = 拿到锁；exit 3 = 还在排队，重跑同一条 acquire 继续等（排位保留）。
# 持有者超过 SIM_LOCK_TTL_MIN 分钟（默认 10）没续期视为过期，下一个人自动接手；
# 排队者超过 3 分钟没重跑 acquire 视为放弃排队。
# 锁放在 git 公共目录（所有 worktree 共享，不进提交）。
set -u

TTL_MIN="${SIM_LOCK_TTL_MIN:-10}"
WAIT_SEC="${SIM_LOCK_WAIT_SEC:-100}"
TICKET_TTL_SEC=180

common_dir="$(git rev-parse --git-common-dir 2>/dev/null)" || {
  echo "sim-lock: not inside a git repository." >&2
  exit 2
}
BASE="$(cd "$common_dir" && pwd)"
LOCK="$BASE/sim-lock"
QUEUE="$BASE/sim-queue"
mkdir -p "$QUEUE"

usage() { sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }
safe_label() { printf '%s' "$1" | tr -c 'A-Za-z0-9._-' '-'; }
mtime() { stat -c %Y "$1" 2>/dev/null || stat -f %m "$1"; }
age_sec() { echo $(( $(date +%s) - $(mtime "$1") )); }
holder() { head -n 1 "$LOCK/holder" 2>/dev/null; }

clear_stale() {
  if [ -d "$LOCK" ]; then
    if [ ! -f "$LOCK/holder" ] || [ "$(age_sec "$LOCK/holder")" -ge $(( TTL_MIN * 60 )) ]; then
      echo "sim-lock: 清掉过期的锁（$(holder)）。" >&2
      rm -rf "$LOCK"
    fi
  fi
  for t in "$QUEUE"/*.ticket; do
    [ -f "$t" ] || continue
    [ "$(age_sec "$t")" -ge "$TICKET_TTL_SEC" ] && rm -f "$t"
  done
}

my_ticket() { ls "$QUEUE"/*__"$1".ticket 2>/dev/null | head -n 1; }
first_ticket() { ls "$QUEUE"/*.ticket 2>/dev/null | sort | head -n 1; }

cmd="${1:-}"; shift || true
case "$cmd" in
  acquire)
    [ $# -ge 1 ] || usage
    me="$(safe_label "$1")"; shift
    note="${*:-}"
    clear_stale
    if [ "$(holder)" = "$me" ]; then
      touch "$LOCK/holder"
      echo "sim-lock: 已持有，已续期（$TTL_MIN 分钟）。"
      exit 0
    fi
    ticket="$(my_ticket "$me")"
    if [ -z "$ticket" ]; then
      ticket="$QUEUE/$(date +%s)$$__$me.ticket"
      : > "$ticket"
    fi
    deadline=$(( $(date +%s) + WAIT_SEC ))
    announced=""
    while :; do
      touch "$ticket"
      clear_stale
      if [ "$(first_ticket)" = "$ticket" ] && mkdir "$LOCK" 2>/dev/null; then
        printf '%s\n%s\n' "$me" "$note" > "$LOCK/holder"
        rm -f "$ticket"
        echo "sim-lock: 拿到模拟器，轮到你了。用完立刻 release；超过 $TTL_MIN 分钟要重跑 acquire 续期。"
        exit 0
      fi
      if [ -z "$announced" ]; then
        pos="$(ls "$QUEUE"/*.ticket 2>/dev/null | sort | grep -n -F "$ticket" | cut -d: -f1)"
        echo "sim-lock: 模拟器正被 $(holder) 使用或前面有人排队，你排第 ${pos:-?} 位，等待中..."
        announced=1
      fi
      [ "$(date +%s)" -ge "$deadline" ] && break
      sleep 3
    done
    echo "sim-lock: 还没轮到（当前持有者 $(holder)）。重跑同一条 acquire 继续排队，排位保留；期间不要碰模拟器。" >&2
    exit 3
    ;;
  release)
    [ $# -ge 1 ] || usage
    me="$(safe_label "$1")"
    rm -f "$QUEUE"/*__"$me".ticket
    if [ "$(holder)" = "$me" ]; then
      rm -rf "$LOCK"
      echo "sim-lock: 已释放，下一个人可以用了。"
    else
      echo "sim-lock: 你没有持有锁（当前持有者：$(holder)），已撤掉你的排队。"
    fi
    ;;
  status)
    clear_stale 2>/dev/null
    if [ -d "$LOCK" ]; then
      echo "使用中: $(holder)（$(( $(age_sec "$LOCK/holder") / 60 )) 分钟前拿锁/续期）$(sed -n 2p "$LOCK/holder")"
    else
      echo "使用中: 无"
    fi
    i=0
    while IFS= read -r t; do
      [ -n "$t" ] || continue
      i=$((i + 1)); b="$(basename "$t" .ticket)"
      echo "排队 $i: ${b#*__}"
    done <<EOF
$(ls "$QUEUE"/*.ticket 2>/dev/null | sort)
EOF
    [ "$i" = 0 ] && echo "排队: 无"
    ;;
  *) usage ;;
esac
