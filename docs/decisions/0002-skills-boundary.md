# 0002 Skills Boundary

## Status

Accepted

## Context

项目同时被多个 AI 工具开发（Claude Code、Codex、WorkBuddy、agy 等）。skill 如果写进业务行为或接口细节，会和 `docs/` 漂移；如果每个工具各放一份，也会漂移。

## Decision

- skill 只放**流程**：何时用、读哪些文档、查哪条代码链、跑哪个检查、报告写什么。不放当前业务真相、完整接口契约或大段重复的项目规则。
- 项目专用 skill 的真源在 `.agents/skills/<name>/`（agy 直接读；`.agents/skills.json` 指向该目录）。`.claude/skills/<name>/SKILL.md` 只保留 `name` / `description` 和一行指向真源的路径，不写正文、不用软链接。
- 只给某一个工具用的 skill（会让别的工具递归调用自己之类）整个放在该工具目录。
- 跨项目通用的 skill 不放进项目仓库，放全局（dev-kit 仓库 → `~/.claude/skills/` 软链接）。

## Consequences

- 改 skill 只改 `.agents/skills/`；新增时在 `.claude/skills/` 补同名入口。
- 业务真相只在 `docs/features/` 与 `docs/common/`。
