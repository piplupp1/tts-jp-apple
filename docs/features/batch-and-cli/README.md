---
doc_type: feature
domain: tooling
truth_mode: current-state
status: implemented
---

# 离线批量合成与交互式 CLI

## 概要

包含离线批量克隆脚本 `scripts/run_yuna_demo.py`、校验脚本 `scripts/check_*.py`，以及来自上游的交互式终端应用 `main.py`。

## 当前真相

- **`scripts/run_yuna_demo.py`**：进程内直接加载模型（不走 HTTP 服务），读取 `id,content` 格式 CSV 输出 `<out-dir>/<id>.wav`（默认跳过已存在文件，可用 `--overwrite` 覆盖）。按 `--batch-size` 与 `--max-batch-chars` 动态分批，失败时降级到 `--fallback-batch-size` 重试，支持 `--start-row` 断点续跑及淡入 + 低底噪尾静音后处理。
- **`main.py`**：上游交互式终端，支持 1.7B / 0.6B 的 CustomVoice、VoiceDesign、VoiceCloning 三种模式；按工作目录相对路径 `./models/<folder>` 解析权重，录音保存在 `voices/`，需从仓库根目录运行。
- **校验脚本**：`scripts/check_mlx_fixes.py` 验证 `ConvTranspose1d` 分块补丁与 CPU 一致；`scripts/check_fast_tts.py` 验证 `qwen3_fast.generate` 与原版 `Model.generate` 逐位一致。

## 入口

- `scripts/run_yuna_demo.py`、`scripts/check_mlx_fixes.py`、`scripts/check_fast_tts.py`、`main.py`
