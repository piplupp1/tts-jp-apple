---
doc_type: feature
domain: tts
truth_mode: current-state
status: implemented
---

# 1.7B 主 TTS 服务（`/v1/tts` 与 `/v1/tts/stream`）

## 概要

主服务监听 `127.0.0.1:7790`，基于 `Qwen3-TTS-12Hz-1.7B-Base-8bit`（`mlx-audio`）提供同步与流式离线语音合成，支持声纹向量缓存、心跳保活与空闲自动卸载。

## 当前真相

- **接口与锁**：`POST /v1/tts` 在线程池中于 `MODEL_LOCK` 与 `MLX_LOCK` 下串行合成；`POST|GET /v1/tts/stream` 在锁内迭代 `next(gen)`，在锁外 `yield` WAV 头与 PCM 数据，避免慢客户端阻塞并发请求。
- **编译提速**：默认启用 `qwen3_fast.py`（`SPEECH_SERVER_FAST_TTS=1`），将每 token 的 15 步 code predictor 编译为单张计算图，同随机种子下与 `Model.generate` 逐位一致；卸载时必须调用 `qwen3_fast.reset()` 释放闭包引用。
- **声纹缓存与中文自动选择**：`SPEAKER_PROFILE_CACHE`（16 项 LRU）与 `<stem>_speaker_profile.npz` sidecar 缓存 `2048` 维声纹向量；未传 `ref_audio` 且 `lang_code` 为 `chinese`/`zh` 时自动选用 `SPEECH_SERVER_ZH_SPEAKER_PROFILE`（默认 `ref-audio/yuna_zh_speaker_profile.npz` 或 `yuna_zh.wav`）。
- **音质与截断防护**：`mlx_fixes.apply()` 分块计算 `ConvTranspose1d`（修复 >1.36 s 音频开头损坏）并在步长 1..3 抑制前导死静音循环（修复短句促音尾音丢失）；输出统一加 20 ms 淡入、15 ms 淡出及 160 ms 低底噪尾静音；短文本（≤ 20 字）未传 `max_tokens` 时限幅为 `max(32, min(default, len*8))`；输出 < 0.3 s 直接报错。
- **生命周期**：启动默认加载 TTS 并通过 `mx.set_wired_limit` 锁定权重；`SPEECH_SERVER_TTS_IDLE_UNLOAD_SECONDS`（默认 120 s）无心跳/请求后卸载，支持 `POST /v1/heartbeat[?wait=true]` 与 `POST /v1/services/tts/{on|off}`。

## 入口

- `speech_server.py`（`synthesize_wav_bytes`、`tts`、`tts_stream`、`heartbeat`、`lifespan`）
- `qwen3_fast.py`、`mlx_fixes.py`
