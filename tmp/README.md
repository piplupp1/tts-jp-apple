# tmp/ — 临时工作区

本目录除本文件外不纳入 git（见 `.gitignore`），存放批处理产物、中间数据、需求 brief 与 review 记录。

| 路径 | 用途 |
|---|---|
| `specs/` | 需求 brief、review 包、findings（`docs/runbooks/dev-workflow.md`），保留不删、也不提交 |
| `subagent-runs/` | 子 CLI 运行记录（`subagent-cli` 技能写入） |

## 清理策略

- 修改时间超过 **3 个月**的临时脚本、导出数据可直接清除；`specs/` 与正在被脚本读写的目录除外。
- 清除前先确认没有批任务仍在读写该目录。
- 长期保留的目录在上表登记用途和保留原因。
