# Roles

实现约束（不是业务真相）。每个技术层一篇，章节固定为 `Purpose` / `Read This When` / `Hard Rules` / `Project Patterns`（可选）/ `Do Not` / `Verification`。

| Role | 何时读 |
|---|---|
| `docs/roles/bugfix.md` | 任何修 bug / 回归任务（累加在触及层 role 之前） |
| `docs/roles/doc-writer.md` | 文档结构、路由、模板、AI 入口改动 |
| `docs/roles/server.md` | `speech_server.py`、`qwen3_fast.py`、`mlx_fixes.py`、`main.py` 改动 |
| `docs/roles/scripts.md` | `scripts/` 批量合成与校验脚本改动 |
| `docs/roles/infra.md` | `manage_service.sh`、`tools/swiftbar/`、`requirements.txt`、仓库卫生改动 |
