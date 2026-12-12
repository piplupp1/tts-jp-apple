---
doc_type: feature
domain: infra
truth_mode: current-state
status: implemented
---

# launchd 服务托管与 SwiftBar 菜单栏插件

## 概要

提供 macOS `LaunchAgent` 一键安装/启停脚本 `manage_service.sh` 与 SwiftBar 菜单栏状态控制插件 `tools/swiftbar/speech-server.10s.sh`。

## 当前真相

- **`manage_service.sh`**：生成并管理 `~/Library/LaunchAgents/com.local.speech-server.plist`（`RunAtLoad` + `KeepAlive`，固定 `--port 7790`）。生成的 plist 故意省略 `WorkingDirectory` 并将 launchd 标准输出/错误写入 `~/Library/Logs/speech-server/`，避免外接盘权限导致 `EX_CONFIG=78`。
- **SwiftBar 插件**：`tools/swiftbar/speech-server.10s.sh` 每 10 秒轮询 `launchctl list` 与 `http://127.0.0.1:7790/health`，通过 `sfconfig`（Palette 模式）显示状态颜色（绿=TTS 已加载，蓝=进程在线但 TTS 已卸载，橙=加载中，红=异常退出），并提供启停、TTS/STT 预加载/卸载、日志查看与配置链接菜单。

## 入口

- `manage_service.sh`、`tools/swiftbar/speech-server.10s.sh`
