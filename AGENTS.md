# AGENTS.md

Shared instructions for AI coding agents working on tts-jp-apple (local offline Qwen3-TTS via `mlx-audio` + `mlx-whisper` STT HTTP server for Apple Silicon, macOS + Metal only). Human setup, API examples, and the env-var table live in `README.md`; task routing and current truth live in `docs/`.

## Minimal Read Path

For implementation work, read only:

1. this file;
2. one matching row in `docs/README.md`;
3. the feature doc and the one touched-layer role named by that row (bug or regression: also `docs/roles/bugfix.md`);
4. the relevant code and scripts.

Add another document only when a concrete unresolved dependency requires it. Never preload whole feature, common, role, planned, todo, or skill directories. For a document over 200 lines, run `rg -n '^#' <file>` first and read only the matching sections. Documentation wording fixes read only the target document.

Read these only when the trigger applies:

| Trigger | Read first |
|---|---|
| 非平凡代码改动（开发 / 修 bug / 重构；部署与纯文档除外） | `docs/runbooks/dev-workflow.md`：问用户开发与 review 分工 → 需求 brief → 开发 → review 两轮门禁通过才部署与 commit |
| 用户能看到的改动（菜单栏图标/文案、对外交互行为；平凡改动也算） | `docs/runbooks/ui-style-confirmation.md`：开工前先让用户确认样式 |
| 重启 / 重载本机常驻服务并做真实模型冒烟验证 | `docs/runbooks/service-reload.md` + 全局技能 `restart-host-service-from-agent` |
| 跟进上游 `kapi2800/qwen3-tts-apple-silicon` 更新 | `docs/runbooks/upstream-sync.md` |
| 环境、MLX、音频、launchd 等已验证事实或踩坑 | `docs/common/agent-facts.md`（索引，只开命中的主题文件）；新事实写进对应主题文件，不要只写进私有记忆 |
| 任务要提 PR，或用户要 worktree / 开分支 / 并行开发 | skill `worktree-mode`（自动走，不用再问） |
| 使用全局技能（dev-kit：worktree-mode、review、restart-host-service-from-agent 等）前 | `docs/common/facts/skill-notes.md` 里对应的一节（占位符取值 + 本项目规则） |
| 任何破坏性命令之前 | `.agents/rules/safety.md`（对所有任务生效；不自动加载 `.agents/rules/` 的智能体必须先读） |

## Source Of Truth

- User acceptance criteria define the requested outcome.
- Current code and verification scripts define existing runtime behavior.
- `docs/features/**/*.md`: intended current product behavior.
- `docs/common/**/*.md`: stable cross-feature architecture, contracts, and verified facts.
- `docs/roles/*.md`: implementation constraints, not business truth.
- `README.md`: human-facing usage, API examples, and env-var reference.
- `docs/planned/**/*.md`: unimplemented designs only. `docs/todo/**/*.md`: raw requirements only. `docs/archive/`: historical plans only.

When code and current-state docs disagree, verify the runtime behavior, implement the requested outcome, and update the stale side in the same task. Never treat planned, todo, or archived documents as implemented behavior.

## Implementation Rules

- Make the smallest safe change that satisfies the request.
- Reuse existing APIs, locks, speaker-profile helpers, utilities, and installed dependencies.
- Prefer deletion or a local change over new abstractions, dependencies, configuration, or boilerplate.
- **Public repo**: `ref-audio/*`, `data/*`, `legacy/`, `experiments/`, business-private scripts, and `CLAUDE.local.md` are gitignored on purpose — never `git add -f` them. Never put machine-specific absolute paths, bucket names, or credentials into tracked files.
- Do not modify or run anything in `legacy/`.
- STT stays MLX-only. Never add a CPU / `openai-whisper` fallback; failures must surface as errors.
- New config: add a `SPEECH_SERVER_*` env var, keep the legacy `YUNA_TTS_*` fallback, and document it in `README.md`.
- `patch_transformers_tokenizer_loader()` exists in both `speech_server.py` and `scripts/run_yuna_demo.py`; change both together.
- `mlx_fixes.apply()` must run before any audio decode (server and batch script).
- Inspect the repository before asking questions. Ask only when an unresolved choice materially changes the result, or when your tool's own entry file (for example `CLAUDE.md`) defines a confirmation step.
- Use `grill-me` whenever a bug fix, design or feature change leaves you with a real open question, and when the user asks to be grilled or to stress-test a design: ask instead of building on a guess that will need rework.
- Specialized skills are execution aids, not product truth. Cross-project skills live globally (dev-kit) and are never copied into this repo; project differences go in `docs/common/facts/skill-notes.md`. Project-specific skills go in `.agents/skills/`.

## Documentation Sync

Update `README.md` when API shape, env vars, or user-visible behavior change; update `docs/features/**` for feature behavior; update `docs/common/architecture.md` when internal mechanics (locks, worker pool, lifecycle) change. Do not write change history or PR narratives into current-state docs. Structure changes: `docs/roles/doc-writer.md`.

**经验回写**：任务中验证过的环境事实、工具坑、可复用的排查方法，收尾前写进 `docs/common/facts/<主题>.md`（跨项目通用的再同步到 dev-kit 的 `engineering-lessons` 技能）。

## Git 与多智能体协作

`dev` 是日常分支，开发、测试、部署都在 `dev` 工作区做，可能同时有多个智能体在改。`main` 只记录已发布的提交，`upstream-main` 只读跟踪上游，平时不要向这两个分支 checkout、commit 或 push（`upstream` 远端仅用于 `fetch`）。

**主工作区永远留在 `dev`**：所有智能体共用这个目录，在这里切分支会把别人一起切走。要提 PR 或要独立分支的任务走 skill `worktree-mode`。

1. **开工先登记区域，改完再释放**。区域：`server` | `scripts` | `docs` | `infra`。跨区域分别登记；`<label>` 是本任务短名，全程不变。
   ```bash
   bash scripts/ai/agent-claim.sh status                           # 先看谁在改什么
   bash scripts/ai/agent-claim.sh claim <area> <label> "<一句话任务>" # 开工；长任务每 30 分钟重跑一次续期
   bash scripts/ai/agent-claim.sh release <area> <label>            # 提交完或放弃后
   ```
2. **部署前同区域不能有别人在改**：`bash scripts/ai/agent-claim.sh check <area> <label>`，exit 3 就先做别的或等对方释放。别人改到一半导致你验证失败时，报告即可，不要修别人的文件。
3. **开发完成后立刻提交**（用户不必再说）：验证通过、且非平凡改动过了 review 门禁之后再 commit。**只提交自己的文件**：`git add <具体路径>`；禁止 `git add -A` / `git add .` / `git commit -a`。提交信息用 `feat(scope): 中文说明`。
4. **不动别人的未提交改动**：禁止 `git stash`、`git checkout -- <文件>`、`git restore`、`git reset --hard`、`git clean`、`git pull --rebase --autostash`。目标文件已有不是你做的改动时，先看 `agent-claim.sh status`，必要时停下问用户。
5. **commit 后 `git push origin dev`**（用户不必再说）：先 `git fetch origin`；只领先就直接推；落后时 `git rebase origin/dev`，但工作区有别人的未提交改动时不要 rebase，先告诉用户。不要强推，绝不顺手 push `main` 或 `upstream-main`。
6. **独占本机 Metal 大模型基准测试或 `7790` 常驻服务重载**：用前 `bash scripts/ai/sim-lock.sh acquire <label> "<做什么>"`（exit 3 = 还在排队，重跑继续等），用完立刻 `release`。

## Verification

Run the narrowest relevant checks first.

```bash
bash scripts/check-docs.sh                        # 文档结构、路由与预算检查
.venv/bin/python scripts/check_mlx_fixes.py       # 改 mlx_fixes.py 或升级 mlx 必跑，必须输出 PASS
.venv/bin/python scripts/check_fast_tts.py        # 改 qwen3_fast.py / 采样补丁或升级 mlx / mlx-audio 必跑，必须输出 PASS: bit-identical
```

**等于发布（门禁通过后执行）**：改动 `speech_server.py` / `qwen3_fast.py` / `mlx_fixes.py` / `manage_service.sh` 后，按 `docs/runbooks/service-reload.md` 重载 `com.local.speech-server`（单端口 `7790` + UDS lite workers）并对真实模型实测 `/health`、`/v1/tts`、`/v1/lite/services`、`/v1/lite/tts`、`/v1/transcribe?language=ja`。

## Bugs Found Outside Scope

Do not silently ignore a reproducible issue. Fix it only when safely in scope; otherwise report it under known risks. Do not create a GitHub issue unless the user or the active task requires it.

## Completion Report

Report only: changed behavior/files; checks run and results; docs updated, or why none were needed; known risks or gaps.

## Temporary Files

Put scratch files and temporary data in repository `tmp/` (gitignored; briefs and review findings go in `tmp/specs/`) or `/tmp`, never inside product source directories.
