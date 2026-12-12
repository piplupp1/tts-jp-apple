# Runbooks

按步骤执行的流程。由 `AGENTS.md` 的触发表或 `docs/README.md` 路由进来，不要预读。

| Runbook | 何时用 |
|---|---|
| `docs/runbooks/dev-workflow.md` | 非平凡代码改动：需求确认 → 开发 → review 两轮门禁 |
| `docs/runbooks/dev-workflow-review-cli.md` | 方式 B：要调外部 review CLI 时的命令与落盘规则 |
| `docs/runbooks/ui-style-confirmation.md` | 用户能看到的改动，开工前确认样式 |
| `docs/runbooks/service-reload.md` | 重载本机 launchd 常驻服务并对真实模型做冒烟验证 |
| `docs/runbooks/upstream-sync.md` | 跟进上游 `kapi2800/qwen3-tts-apple-silicon` 更新 |
