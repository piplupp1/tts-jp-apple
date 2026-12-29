---
doc_type: feature
domain: stt
truth_mode: current-state
status: implemented
---

# STT 语音识别（`/v1/transcribe` 与 `/v1/stt`）

## 概要

基于 `mlx-whisper`（默认 `mlx-community/whisper-large-v3-turbo`）提供本地离线语音转文本与词级时间戳后处理，按需加载、空闲自动卸载。

## 当前真相

- **MLX 独占**：只走 Apple Silicon MLX GPU，已彻底禁用 CPU `openai-whisper` 回退，MLX 异常直接返回 HTTP 500。
- **按需加载与锁顺序**：默认启动不加载 STT（`SPEECH_SERVER_STT_ENABLED=0`）；收到请求时由 `_run_whisper` 按 `SERVICE_LOCK -> STT_LOCK -> MLX_LOCK` 顺序加载并推理；空闲超过 `SPEECH_SERVER_STT_IDLE_UNLOAD_SECONDS`（默认 120 s）自动卸载并清理 `mlx_whisper.transcribe.ModelHolder`。
- **输入与依赖**：支持任意常见音频格式字节流（按文件头 `_guess_audio_suffix` 嗅探后缀）；导入时若 `PATH` 缺 `ffmpeg`，自动将 `imageio-ffmpeg` 二进制软链至 `.venv/bin/ffmpeg`。
- **时间戳后处理**：用词级时间戳收紧每段起止时间，丢弃 ≤ 0.2 s 的碎片，并对重叠片段去重和重排，返回 `{"segments": [...]}`。
- **`words=true`**：每段附带词级时间 `words: [{start, end, text}]`，并启用温度回退（某段陷入重复输出时升温重解）。默认 `false`，此时固定 `temperature=0.0`。

## 入口

- `speech_server.py`（`transcribe`、`_do_transcribe`、`_run_whisper`、`set_stt_enabled`）
