# Docs Index

任务路由表。先匹配一行任务，再匹配一行功能，只读命中的文档；读取规则与真相层级见 `AGENTS.md`。

## Task Router

用户能看到的改动同样累加：先读 `docs/runbooks/ui-style-confirmation.md`（开工前让用户确认样式），再选下面命中的一行。

Bug 路由是累加的：先读 `docs/roles/bugfix.md`（修复方法），再选一个触及层的 role。非平凡代码改动同样累加：先读 `docs/runbooks/dev-workflow.md`（流程与 review 门禁），再选下面命中的一行。

| Task | Minimum read |
|---|---|
| HTTP TTS / 0.6B Lite / STT 服务、声纹缓存、编译提速、MLX 补丁、终端 CLI | 命中的 `docs/features/<功能>/README.md` + `docs/roles/server.md`（涉及内部锁或生命周期加读 `docs/common/architecture.md`） |
| 离线 CSV 批量克隆与一致性校验脚本（`scripts/run_yuna_demo.py`、`scripts/check_*.py`） | `docs/features/batch-and-cli/README.md` + `docs/roles/scripts.md` |
| launchd 常驻托管、SwiftBar 菜单栏插件、依赖与仓库卫生 | `docs/features/service-and-menubar/README.md` + `docs/roles/infra.md` |
| 重载本机常驻服务并做真实模型冒烟验证 | `docs/runbooks/service-reload.md` |
| 跟进上游 `kapi2800/qwen3-tts-apple-silicon` 更新 | `docs/runbooks/upstream-sync.md` |
| Documentation structure, routing, migration, or template | `docs/roles/doc-writer.md` + affected index/document |
| Build / deploy / environment pitfalls, verified facts | `docs/common/agent-facts.md`（索引） |
| Unimplemented design | matching `docs/planned/**/*.md` + minimum current-state baseline |
| Raw requirement review | matching `docs/todo/**/*.md`; do not treat it as current truth |

## Feature Lookup

功能清单与入口见 `docs/features/README.md`。

If no row matches, locate candidates before reading them:

```bash
rg -n "keyword" docs/features docs/common
```

## Repo Map

脚本在 `scripts/`（`scripts/ai/` 是多智能体守卫）；共享 skills / rules 在 `.agents/`。

下列目录**默认不读不搜**，全仓搜索加 `rg -g '!{tmp,build,logs,outputs,models,ref-audio,data,voices,legacy,experiments}/**'`：

| 目录 | 内容 | 例外 |
|---|---|---|
| `tmp/` `build/` `logs/` `outputs/` | 生成物，不入库 | 自己任务的 `tmp/specs/` brief |
| `models/` `ref-audio/` `data/` `voices/` | 大权重与本地私有资产，不入库 | 无 |
| `legacy/` `experiments/` | 历史原型与实验，不入库且禁止修改/运行 | 无 |

## Health Check

After document structure, metadata, or routing changes run `bash scripts/check-docs.sh`. Errors indicate invalid metadata or dead references; warnings are maintainability suggestions.
