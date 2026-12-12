# Claude Code Project Skills

技能真源统一在 `./.agents/skills/`（agy 直接读取；Claude Code 通过本目录的入口文件引用）。

本目录每个 `<name>/SKILL.md` 只保留 `name` / `description` 供 Claude Code 触发，正文是一行文字路径，指向 `./.agents/skills/<name>/SKILL.md`。

- 新增或修改技能：只改 `./.agents/skills/<name>/`，然后在这里补一个同名入口文件 `<name>/SKILL.md`：
  ```markdown
  ---
  name: <name>
  description: <和 .agents/skills/<name>/SKILL.md 相同的描述>
  ---

  完整内容在 `./.agents/skills/<name>/SKILL.md`（相对仓库根目录），先读它再按其中步骤执行。
  本文件只是给 Claude Code 的入口，不要在这里改内容，改 `.agents/skills/<name>/`。
  ```
- 不要在本目录写技能正文，也不要用软链接。
- 例外：只给 Claude Code 用、不能让其它工具读到的技能，整个目录直接放在本目录。
- 跨项目通用的技能不进项目仓库，装在全局（dev-kit `install.sh` → `~/.claude/skills/` 和 `~/.agents/skills/`）；本项目的差异写进 `docs/common/facts/skill-notes.md`。
- 当前业务真相在 `docs/features/**/*.md` 与 `docs/common/*.md`，不写进技能。
