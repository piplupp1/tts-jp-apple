"""Workarounds for MLX and Qwen3-TTS bugs that affect this service. Call `apply()` once before decoding audio.

1. MLX 0.30.3 Metal `conv_transpose1d` returns wrong values at the start of the output once
   batch * output length exceeds ~32768 frames (CPU is correct, plain conv1d is fine). The Qwen3-TTS codec
   decoder upsamples with ConvTranspose1d to 24 kHz, so every clip longer than ~1.36 s had its first
   part overwritten: the opening words came out as near-silence or garbage. We compute the op per batch
   item in time chunks whose outputs stay well below that size and add the overlaps; the result matches
   the CPU reference to normal float error, and is faster with a lower memory peak than the raw op on
   long clips. Re-check with scripts/check_mlx_fixes.py after upgrading mlx.

2. Qwen3-TTS 12Hz talker multi-frame leading dead-silence loop: at codec step 0 the talker emits `1995`
   (initial pre-speech frame). Depending on code_predictor sub-codebooks 1..15 at step 0, ~70% of seeds
   enter a 6-frame (~480 ms) dead-silence chain (`1995 -> 215 -> 212 -> 1181 -> 462 -> 1225/251/690`)
   before vocal onset at step 6. Because Qwen3-TTS's streaming text-feeding schedule consumes one text
   token per codec step (`trailing_text_hidden`), short phrases (3–5 BPE tokens, e.g. `知らなかった。`
   where `なかった` is a single token `128485`) have all their text tokens—including `tts_eos_embed`—fed
   into the KV cache during those 480 ms of initial silence before the voice even starts speaking.
   When synthesis later reaches a sokuon `っ` closure (`178`) before a downstepped final mora (`た`),
   the long-past `tts_eos_embed` causes premature `codec_eos_token_id` (`2150`), either devoicing `ta`
   into a faint whisper token (`1177`/`1570`), dropping the `a` vowel (`1394 -> EOS`), or cutting off
   mid-vowel (`272 -> EOS`). Suppressing the dead-silence continuation tokens at codec steps 1..3 in
   `Model._sample_token` makes the talker transition directly to pre-speech breath (`2042`) at step 1
   and begin speaking at step 2 (~160 ms), keeping text feeding aligned with vocal onset across both
   `Model.generate` and `qwen3_fast.generate` while preserving bit-identical parity between them.
"""

import mlx.core as mx
import mlx.nn as nn
from mlx_audio.tts.models.qwen3_tts.qwen3_tts import Model as Qwen3TTSModel

_MAX_OUT = 16384  # batch * chunk output length, well below the ~32768 where the Metal kernel goes wrong
_orig_call = nn.ConvTranspose1d.__call__
_orig_sample_token = Qwen3TTSModel._sample_token

# Codebook-0 tokens that form the initial dead-silence continuation loop after frame 0 (1995).
_LEAD_SILENCE_LOOP_TOKENS = (
    215, 212, 1181, 462, 1225, 251, 690, 1521, 1494, 1095, 951, 294, 1837, 1068
)


def conv_transpose1d_chunked(x: mx.array, weight: mx.array, stride: int) -> mx.array:
    """Same as mx.conv_transpose1d(x, weight, stride) with padding 0, dilation 1, computed in chunks."""
    batch, length, _ = x.shape
    kernel = weight.shape[1]
    out_len = (length - 1) * stride + kernel
    if batch * out_len <= _MAX_OUT:
        return mx.conv_transpose1d(x, weight, stride)
    if batch > 1:  # the limit is on batch * length, so run the items one by one
        return mx.concatenate(
            [conv_transpose1d_chunked(x[i : i + 1], weight, stride) for i in range(batch)], axis=0
        )
    frames = max(1, (_MAX_OUT - kernel) // stride + 1)
    y = mx.zeros((batch, out_len, weight.shape[0]), dtype=x.dtype)
    for start in range(0, length, frames):
        chunk = mx.conv_transpose1d(x[:, start : start + frames], weight, stride)
        y = y.at[:, start * stride : start * stride + chunk.shape[1]].add(chunk)
    return y


def _chunked_call(self, x: mx.array) -> mx.array:
    if self.padding != 0 or self.dilation != 1 or self.output_padding != 0:
        return _orig_call(self, x)
    y = conv_transpose1d_chunked(x, self.weight, self.stride)
    return y + self.bias if "bias" in self else y


def _sample_token_no_lead_silence_loop(
    self,
    logits: mx.array,
    temperature: float = 0.9,
    top_k: int = 50,
    top_p: float = 1.0,
    repetition_penalty: float = 1.05,
    generated_tokens=None,
    suppress_tokens=None,
    eos_token_id=None,
    min_p: float = 0.0,
) -> mx.array:
    if generated_tokens is not None and 1 <= len(generated_tokens) <= 3:
        suppress_tokens = (
            list(suppress_tokens) + list(_LEAD_SILENCE_LOOP_TOKENS)
            if suppress_tokens
            else list(_LEAD_SILENCE_LOOP_TOKENS)
        )
    return _orig_sample_token(
        self,
        logits,
        temperature=temperature,
        top_k=top_k,
        top_p=top_p,
        repetition_penalty=repetition_penalty,
        generated_tokens=generated_tokens,
        suppress_tokens=suppress_tokens,
        eos_token_id=eos_token_id,
        min_p=min_p,
    )


def apply():
    """Patch nn.ConvTranspose1d and Qwen3-TTS talker sampling in the process (idempotent)."""
    nn.ConvTranspose1d.__call__ = _chunked_call
    Qwen3TTSModel._sample_token = _sample_token_no_lead_silence_loop
