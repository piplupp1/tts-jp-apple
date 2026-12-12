---
doc_type: common
truth_mode: current-state
status: active
---

# 运行时、launchd 与端口事实

- **Python 3.13 only**: `requirements.txt` pins `audioop-lts` (3.13 backport). Venv must be `.venv/` (hard-coded in `manage_service.sh` and the server's PATH setup).
- **Port 7790 busy**: the launchd daemon holds it and the model in memory. `./manage_service.sh stop` before running the server in the foreground.
- **Code changes not taking effect**: the daemon keeps the old process; reload per `docs/runbooks/service-reload.md` (`launchctl kickstart -k` or `./manage_service.sh restart`).
- **Lite workers use Unix Domain Sockets instead of extra TCP ports**: localhost `7791` can be occupied by other local services (e.g. `ai-chat-server`), causing TCP worker binding to fail and respawn every 30 s. Serving 0.6B lite workers over `/tmp/speech-server-<uid>/lite-<pid>-<id>.sock` with `uvicorn(..., uds=...)` + `httpx.AsyncHTTPTransport(uds=...)` avoids all extra TCP port conflicts while keeping `7790` as the single gateway (2026-12-12 实测).
- **External HF cache cold load time**: when `~/.cache/huggingface` is symlinked to an external volume, initial loading of `0.6B` lite workers or `whisper-large-v3-turbo` can take ~8–70 s on cold I/O; keep health/smoke curl timeouts generous (60–120 s) (2026-12-12 实测).
- **launchd EX_CONFIG (78)** happened when the repo lived on an external volume (chdir / log file open failed; Python needed removable-volume access). Fix was moving the repo to the internal disk; plist also omits `WorkingDirectory` and logs to `~/Library/Logs/speech-server/`.
- **STT fails with ffmpeg not found**: mlx-whisper shells out to `ffmpeg`; the server symlinks imageio-ffmpeg's versioned binary to `.venv/bin/ffmpeg` at startup. Check that `imageio-ffmpeg` is installed or `brew install ffmpeg`.
- **Tokenizer load error**: transformers 5.0.0rc3 needs `fix_mistral_regex=True` for the Qwen tokenizer; handled by `patch_transformers_tokenizer_loader()`.
- **Git push "did not receive expected object"**: repo was a shallow clone; `git fetch --unshallow upstream` fixed it.
- **SwiftBar icon color**: `sfcolor` is drawn as a template (white). Use `sfconfig` (base64 JSON, `renderingMode: Palette`, two colors: glyph then circle). SwiftBar runs plugins with a minimal PATH; use absolute binary paths. Refresh manually: `open -g swiftbar://refreshallplugins`.
