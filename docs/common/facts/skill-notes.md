---
doc_type: common
truth_mode: current-state
status: active
---

# 全局技能的项目说明（skill-notes）

dev-kit 的技能装在全局（Claude Code：`~/.claude/skills/`，agy：`~/.agents/skills/`），**不拷进本仓库**。技能里的占位符在本项目的实际取值，以及本项目使用某个技能时的特殊规则和习惯，统一写在这里。用某个全局技能前，先读本文件里对应的那一节。

## 占位符取值

| 占位符 | 本项目取值 |
|---|---|
| `$BASE` | `dev` |
| `$RELEASE` | `main` |

## 各技能的项目规则

### `restart-host-service-from-agent`

- 本项目 LaunchAgent 标签为 `com.local.speech-server`，对外唯一监听端口为 `7790`（两个 0.6B lite worker 走 `/tmp/speech-server-<uid>/lite-*.sock` UDS，不占额外 TCP 端口）。
- 已注册在 `gui/$(id -u)` 的服务优先使用 `launchctl kickstart -k "gui/$(id -u)/com.local.speech-server"` 原地重启；完整冒烟步骤见 `docs/runbooks/service-reload.md`。

### `worktree-mode` / `sync-to-dev`

- 严禁向 `upstream-main`（上游只读分支）或 `upstream` 远端提交/推送；发布分支 `main` 仅在明确发布时合入。
- 开新 worktree 时注意 `ref-audio/*`、`data/*`、`models/`、`CLAUDE.local.md` 均在 `.gitignore` 中，不随 git 检出，严禁 `git add -f`。
