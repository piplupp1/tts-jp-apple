# Purpose

Enforce concurrency safety, MLX/Metal stability, and API/config conventions across the HTTP speech server and inference modules (`speech_server.py`, `qwen3_fast.py`, `mlx_fixes.py`, `main.py`).

# Read This When

- Editing `speech_server.py`, `qwen3_fast.py`, `mlx_fixes.py`, or `main.py`.
- Changing TTS/STT endpoints, engine lifecycle, speaker profile caching, UDS lite workers, or MLX patches.

# Hard Rules

- **Lock order**: Always acquire locks in `SERVICE_LOCK -> MODEL_LOCK/STT_LOCK -> MLX_LOCK` order. Never load a model while holding `MODEL_LOCK` or `STT_LOCK`.
- **Single-GPU serialization**: All MLX calls (model load, warm-up, generate, transcribe, `clear_cache`) inside a process must hold `MLX_LOCK`. Concurrent synthesis uses separate UDS worker processes, never two MLX generations in one process.
- **Patches before decode**: `mlx_fixes.apply()` must run before any audio decoding.
- **Tokenizer sync**: `patch_transformers_tokenizer_loader()` must stay identical between `speech_server.py` and `scripts/run_yuna_demo.py`.
- **Fast path parity & unload**: `qwen3_fast.generate` must stay bit-identical to `Model.generate` for the same seed. Unloading TTS must call `qwen3_fast.reset()` to release compiled closures.
- **Model-scoped profiles**: `PROFILE_TAG` isolates non-built-in model `.npz` sidecars (`1.7B` 2048-dim vs `0.6B` 1024-dim); never share vectors across different `enc_dim` models.
- **STT MLX-only**: Never add a CPU / `openai-whisper` fallback; surface errors directly.
- **Config naming**: New env vars use `SPEECH_SERVER_*` with `YUNA_TTS_*` fallback, documented in `README.md`.

# Project Patterns

- Stream chunks are stepped under `MODEL_LOCK` and yielded outside the lock so slow HTTP clients do not block concurrent requests.
- Lite workers listen on private Unix domain sockets (`/tmp/speech-server-<uid>/lite-<main_pid>-<id>.sock`) behind `/v1/lite/*` so only port `7790` is bound on localhost.

# Do Not

- Do not bind extra TCP ports for internal lite workers unless explicitly requested.
- Do not let `main.py` break its CWD-relative `./models/<folder>` resolution.
- Do not write machine-specific paths, bucket names, or credentials into tracked files.

# Verification

- `.venv/bin/python scripts/check_mlx_fixes.py` (must print `PASS: fixed path matches CPU`).
- `.venv/bin/python scripts/check_fast_tts.py` (must print `PASS: bit-identical`).
- Reload and smoke-test the live daemon per `docs/runbooks/service-reload.md`.
