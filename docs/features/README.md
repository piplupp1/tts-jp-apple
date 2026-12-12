# Features

每个功能一个目录：`docs/features/<功能>/README.md` 是导航摘要（概要 + 当前真相 + 子文档链接），细节拆到同目录子文档。frontmatter 与章节要求见 `docs/roles/doc-writer.md`。

| Feature / keywords | Start here |
|---|---|
| 1.7B 主 TTS 合成、流式 `/v1/tts/stream`、心跳、声纹缓存、中文默认声纹、MLX 补丁 | `docs/features/tts-server/README.md` |
| 0.6B 双实例 UDS Lite 网关 `/v1/lite/tts`、`/v1/lite/services`、排队与自愈 | `docs/features/lite-tts/README.md` |
| STT 语音识别 `/v1/transcribe`、`/v1/stt`、`mlx-whisper`、词级时间戳 | `docs/features/stt-transcribe/README.md` |
| 离线批量克隆 `scripts/run_yuna_demo.py`、上游交互式终端 `main.py` | `docs/features/batch-and-cli/README.md` |
| launchd 常驻托管 `manage_service.sh`、SwiftBar 菜单栏插件 | `docs/features/service-and-menubar/README.md` |
