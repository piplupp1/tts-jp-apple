# Purpose

Keep project documentation concise, routable, and explicit about whether it describes current behavior or future design.

# Read This When

- Adding, splitting, moving, or deleting documents.
- Changing document routing, metadata, templates, or AI instructions.
- Converting raw requirements or plans into current-state documentation.

Small wording corrections should read only the target document.

# Hard Rules

## Truth Modes

- `docs/features/**/*.md`: `truth_mode: current-state`
- `docs/planned/**/*.md`: `truth_mode: planned-design`, `status: planned`
- `docs/todo/**/*.md`: raw requirements only; never current truth
- `docs/roles/*.md`: implementation constraints only; never business truth

## Minimal Frontmatter

Feature documents require only:

```yaml
---
doc_type: feature
domain: <domain>
truth_mode: current-state
status: implemented # or implemented-with-gaps
---
```

Planned documents require only:

```yaml
---
truth_mode: planned-design
status: planned
---
```

Add `doc_type` and `domain` when they improve routing, but do not backfill them mechanically into historical plans.

Add `requirements`, `entrypoints`, `routes`, or `tables` only when the document contains real, useful values. Never add empty arrays or placeholder values for tooling.

## Content Shape

Current-state feature documents require:

1. `Summary / 概要`
2. `Current State / 当前真相`

Add only sections that carry useful information, commonly:

- `Entry Points / 入口`
- `Runtime Flow / 运行链路`
- `API Surface / 接口面`
- `Data Ownership / 数据归属`
- `Invariants / 不变量`
- `Known Gaps / 已知缺口`
- `Change Checklist / 修改清单`

Planned documents require:

1. `Summary / 概要`
2. `Current Baseline / 当前基线`
3. `Target Design / 目标设计`

Other planning sections are optional and should exist only when needed.

Role documents use:

1. `Purpose`
2. `Read This When`
3. `Hard Rules`
4. `Project Patterns` (optional)
5. `Do Not`
6. `Verification`

## Style And Size

- Write business truth in Chinese; keep paths, API fields, metadata keys, and structural headings exact.
- Prefer short bullets, tables, paths, and small examples over narrative history.
- Budgets (`scripts/check-docs.sh` warns): `AGENTS.md` 10KB; `docs/README.md` and `docs/common/agent-facts.md` 6KB; feature README 12KB; other feature/common docs 24KB. Over budget means split by subject, not trim facts.
- `AGENTS.md` holds only rules every task needs. Anything needed by one kind of task goes in a runbook, role, or fact file, with a one-line trigger in `AGENTS.md`.
- Keep role and index files under 200 lines.
- Feature README files are navigation summaries; move detailed API, flow, or ownership information to focused child documents.
- Use exact repository paths and routes that can be located mechanically.

# Project Patterns

- Route from `docs/README.md` to a feature README, then to focused child documents.
- Describe the current state, not the sequence of PRs that produced it.
- Put unimplemented ideas in `docs/planned/` and raw requests in `docs/todo/`; move implemented plans to `docs/archive/plans/`.
- Verified environment facts go in the matching `docs/common/facts/<topic>.md`, routed by the `docs/common/agent-facts.md` index. Facts about one feature go in that feature doc. Facts that hold in any project also go to the global skill `engineering-lessons`.
- When behavior changes, edit the smallest existing current-state document that owns that behavior.

# Do Not

- Do not duplicate the same rule in `AGENTS.md`, `docs/README.md`, a role, and a skill.
- Do not put planned behavior in current-state sections.
- Do not preserve obsolete routing shells after moving content.
- Do not create empty headings, empty frontmatter lists, `N/A`, `TBD`, or placeholder prose.
- Do not turn feature README files into implementation manuals.

# Verification

- New/moved documents: update the smallest affected index or route.
- Forced agent behavior changes: update `AGENTS.md`.
- Deleted/moved documents: remove stale links and references.
- Run `bash scripts/check-docs.sh`.
