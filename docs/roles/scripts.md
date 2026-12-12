# Purpose

Enforce parity and safety rules for offline batch synthesis and verification scripts in `scripts/`.

# Read This When

- Editing `scripts/run_yuna_demo.py`, `scripts/check_fast_tts.py`, or `scripts/check_mlx_fixes.py`.
- Upgrading `mlx` or `mlx-audio` and re-verifying inference behavior.

# Hard Rules

- **Startup patches**: `scripts/run_yuna_demo.py` must call `mlx_fixes.apply()` before decoding audio and keep `patch_transformers_tokenizer_loader()` in sync with `speech_server.py`.
- **Strict verification exits**: `check_mlx_fixes.py` and `check_fast_tts.py` must exit non-zero on any mismatch; never relax tolerances or swallow diffs.
- **Public repo boundary**: Keep business-specific batch scripts (such as `scripts/regenerate_grammar_example_audios.py`) and `data/*` gitignored; never `git add -f` them.

# Project Patterns

- `run_yuna_demo.py` loads the model in-process (independent of the HTTP daemon) and dynamically batches by `--batch-size` / `--max-batch-chars`, falling back to `--fallback-batch-size` on failure.
- Post-processing applies fade-in and low-floor tail silence (`--tail-floor-amplitude`) so downstream importers do not trim exact digital silence.

# Do Not

- Do not modify or run anything in `legacy/`.
- Do not run `check_fast_tts.py` concurrently with another heavy Metal job without `scripts/ai/sim-lock.sh`.

# Verification

- `.venv/bin/python scripts/check_mlx_fixes.py`
- `.venv/bin/python scripts/check_fast_tts.py`
- For `run_yuna_demo.py` changes: run a small `--limit 2` test into `outputs/` and inspect the generated WAVs.
