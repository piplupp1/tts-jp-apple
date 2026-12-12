# Purpose

Keep launchd daemon management, SwiftBar menu bar integration, Python dependencies, and public-repo hygiene reliable on macOS.

# Read This When

- Editing `manage_service.sh`, `tools/swiftbar/speech-server.10s.sh`, `requirements.txt`, or `.gitignore`.
- Debugging service startup, launchd errors, or menu bar status display.

# Hard Rules

- **launchd resilience**: `manage_service.sh` must omit `WorkingDirectory` in the generated plist and log launchd stdout/stderr to `~/Library/Logs/speech-server/` (prevents `EX_CONFIG=78` if moved to an external volume).
- **Minimal SwiftBar PATH**: `tools/swiftbar/speech-server.10s.sh` must use absolute binary paths (`/bin/launchctl`, `/usr/bin/curl`, `/usr/bin/awk`, etc.) and `sfconfig` Palette rendering for icon colors.
- **Pinned MLX parity**: After changing `mlx` or `mlx-audio` versions in `requirements.txt`, run both `scripts/check_mlx_fixes.py` and `scripts/check_fast_tts.py`.
- **Public repo hygiene**: Never commit `models/`, `ref-audio/*`, `data/*`, `voices/*`, `outputs/*`, `logs/`, `legacy/`, `experiments/`, `CLAUDE.local.md`, or machine-specific paths.

# Project Patterns

- `.venv/` (Python 3.13) is hard-coded in `manage_service.sh` and `speech_server.py`'s PATH setup.
- `tools/swiftbar/speech-server.10s.sh` is symlinked into the SwiftBar plugins folder; edits in the repo take effect immediately on refresh.

# Do Not

- Do not run `launchctl unload`/`load` from inside an agent session expecting it to succeed (use `launchctl kickstart -k` or hand off to the user per `docs/runbooks/service-reload.md`).
- Do not push to `main` or `upstream-main` during routine infra work.

# Verification

- `bash scripts/check-docs.sh`
- `plutil -lint ~/Library/LaunchAgents/com.local.speech-server.plist` (after `manage_service.sh` changes)
- Follow `docs/runbooks/service-reload.md` after service config changes.
