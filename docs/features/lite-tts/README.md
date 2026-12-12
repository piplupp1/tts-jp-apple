---
doc_type: feature
domain: tts
truth_mode: current-state
status: implemented
---

# 0.6B 双实例 UDS Lite 网关（`/v1/lite/*`）

## 概要

主服务（`7790`）兼任网关，启动时在后台拉起 `SPEECH_SERVER_LITE_WORKERS`（默认 `2`）个独立 0.6B worker 子进程，通过私有 Unix Domain Socket 通信，对外**不额外占用 TCP 端口**。

## 当前真相

- **单端口 + UDS 通信**：每个 worker 监听 `/tmp/speech-server-<uid>/lite-<main_pid>-<wid>.sock`，主服务启动前清理已退出父进程的残留 `.sock`；日志分别写入 `logs/speech_server_lite_<wid>.log`。
- **并发与排队**：同进程并发两个 MLX 生成会触发 Metal 崩溃，因此采用多进程隔离；`LITE_FREE`（`asyncio.Queue`）按 FIFO 分发空闲 worker 编号，流式请求会占用 worker 至流结束；全忙排队超过 `SPEECH_SERVER_LITE_QUEUE_TIMEOUT`（默认 60 s）返回 `503`。
- **接口面**：
  - `POST /v1/lite/tts`、`POST|GET /v1/lite/tts/stream`：透传请求与流式响应，附带响应头 `X-TTS-Worker`（worker 编号 `1`、`2`）。
  - `GET /v1/lite/services`：并发汇总所有 worker 状态及 `free_workers`。
  - `POST /v1/lite/heartbeat[?wait=true]`：扇出心跳至全部 worker 保持预热。
- **故障自愈与声纹隔离**：遇到 `ConnectError` 或 `_idle_watcher` 每 30 s 巡检发现 worker 退出时自动拉起；worker 通过 `PROFILE_TAG` 生成 `1024` 维独立 `.npz` 声纹缓存，不覆盖主模型 `2048` 维向量。

## 入口

- `speech_server.py`（`_cleanup_stale_lite_socks`、`_spawn_lite_worker`、`_lite_fanout`、`lite_proxy`、`parse_args --uds`）
