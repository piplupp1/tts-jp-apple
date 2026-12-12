# 重载本机常驻服务与端到端冒烟验证

改动 `speech_server.py`、`qwen3_fast.py`、`mlx_fixes.py` 或 `manage_service.sh` 后，按本流程重启 `com.local.speech-server` 并验证真实模型可用。

## 1. 检查并发登记与占锁

```bash
bash scripts/ai/agent-claim.sh check server <task-id>
bash scripts/ai/sim-lock.sh acquire <task-id> "reload speech-server"
```

如果 `agent-claim.sh check` 返回 exit 3，等对方释放后再重载。

## 2. 重启服务

在智能体子会话里优先用 `launchctl kickstart -k` 原地重启已注册的 LaunchAgent（避免 `unload` 后 `load` 报 `5: Input/output error`）：

```bash
launchctl kickstart -k "gui/$(id -u)/com.local.speech-server"
```

若本机尚未安装 plist 或需要更新 plist，由用户在终端执行 `./manage_service.sh install` / `./manage_service.sh restart`（详见全局技能 `restart-host-service-from-agent`）。

## 3. 核实端口、UDS 与健康状态

等待 1.7B 主进程与 0.6B lite workers 加载并预热完成（通常 10–30 秒，外置盘 HF 缓存冷启动可能更久）：

```bash
lsof -iTCP:7790-7799 -sTCP:LISTEN -n -P   # 确认 speech_server 只监听 7790 一个 TCP 端口
ls -la "/tmp/speech-server-$(id -u)/"      # 确认存在 lite-<pid>-1.sock 与 lite-<pid>-2.sock
curl -sf http://127.0.0.1:7790/health
curl -sf http://127.0.0.1:7790/v1/lite/services
```

## 4. 真实模型端到端冒烟验证

临时文件写到 `/tmp/`，不要污染仓库目录：

```bash
# 1) 1.7B 主 TTS（含短句促音尾音用例）
curl -s -D /tmp/tts_17b_h.txt -o /tmp/tts_17b.wav -X POST http://127.0.0.1:7790/v1/tts \
  -H "Content-Type: application/json" -d '{"text": "こんにちは、知らなかった。"}' -m 60
grep -iE '^HTTP|X-TTS' /tmp/tts_17b_h.txt && file /tmp/tts_17b.wav

# 2) 0.6B 双实例并发 Lite TTS（检查 X-TTS-Worker 分别命中 1 与 2）
curl -s -D /tmp/lite_1_h.txt -o /tmp/lite_1.wav -X POST http://127.0.0.1:7790/v1/lite/tts \
  -H "Content-Type: application/json" -d '{"text": "おはようございます。"}' -m 60 & p1=$!
curl -s -D /tmp/lite_2_h.txt -o /tmp/lite_2.wav -X POST http://127.0.0.1:7790/v1/lite/tts \
  -H "Content-Type: application/json" -d '{"text": "今日はいい天気ですね。"}' -m 60 & p2=$!
wait $p1 $p2
grep -iE '^HTTP|X-TTS' /tmp/lite_1_h.txt /tmp/lite_2_h.txt

# 3) STT 识别回环
curl -sf -X POST "http://127.0.0.1:7790/v1/transcribe?language=ja" \
  --data-binary @/tmp/tts_17b.wav -H "Content-Type: application/octet-stream" -m 120
```

## 5. 收尾

```bash
bash scripts/ai/sim-lock.sh release <task-id>
```
