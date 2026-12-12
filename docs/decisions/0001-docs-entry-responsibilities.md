# 0001 Docs Entry Responsibilities

## Status

Accepted

## Context

同一套路由、规则或文件地图被复制进多个入口后，AI 智能体会读到过期或互相矛盾的指令，并改错文档。

## Decision

每个入口只负责一件事：

| Entry | Responsibility |
|---|---|
| `AGENTS.md` | 所有任务都必须遵守的行为、命令和完成报告格式；只放每个任务都需要的规则 |
| `CLAUDE.md` / 其它工具入口 | 一行指向 `AGENTS.md` + 该工具特有的确认步骤 |
| `docs/README.md` | 文档索引与任务路由 |
| `docs/features/**` | 当前产品行为（current-state） |
| `docs/common/**` | 跨功能架构、契约、已验证事实 |
| `docs/roles/*.md` | 各技术层的实现约束 |
| `docs/runbooks/*.md` | 按步骤执行的流程 |
| `docs/planned/` / `docs/todo/` / `docs/archive/` | 未实现设计 / 原始需求 / 历史计划 |

只被某一类任务需要的规则放进 runbook、role 或 fact 文件，在 `AGENTS.md` 里留一行触发条件。

## Consequences

- 改规则只改一个地方；`scripts/check-docs.sh` 校验死链和体积预算。
- 智能体按「AGENTS.md → docs/README.md 一行 → 一篇 feature + 一篇 role」的最短路径读取，不预读整个目录。
