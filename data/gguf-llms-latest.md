# GGUF LLMs Latest

Latest Update = 2026-12-06

## Models

| ID | Model | Quant | Size | Params | Context | Publisher | Files | Date |
|----|-------|-------|------|--------|---------|-----------|-------|------|
| qwen4-35b-a3b-iq4xs | [Qwen4-35B-A3B](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/tree/main/UD-IQ4_XS) | UD-IQ4_XS | 32.0 GB | 35B (3B active) | 262K | unsloth | 2 | 2026-12-03 |
| qwen4-35b-a3b-abl-iq4xs | [Qwen4-35B-A3B-abliterated](https://huggingface.co/SC117/Qwen4-35B-A3B-abliterated-UD-GGUF/tree/main/UD-IQ4_XS) | UD-IQ4_XS | 32.0 GB | 35B (3B active) | 262K | SC117 | 2 | 2026-12-04 |

## Download Links

### qwen4-35b-a3b-iq4xs
- https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf
- https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf

### qwen4-35b-a3b-abl-iq4xs
- https://huggingface.co/SC117/Qwen4-35B-A3B-abliterated-UD-GGUF/resolve/main/UD-IQ4_XS/Qwen4-35B-A3B-abliterated-UD-IQ4_XS-00001-of-00002.gguf
- https://huggingface.co/SC117/Qwen4-35B-A3B-abliterated-UD-GGUF/resolve/main/UD-IQ4_XS/Qwen4-35B-A3B-abliterated-UD-IQ4_XS-00002-of-00002.gguf

## Explanatory Notes

### Why split files?
GGUF files >~10 GB are often split into `-00001-of-000NN` parts.
Both parts must be downloaded into the SAME folder — llama.cpp / LM Studio
auto-joins them by filename convention.

### Quant naming
`UD-IQ4_XS` = Unsloth Dynamic, IQ4_XS quantization (4-bit, ~4.5 bpw,
extra-small). Good balance of quality vs. VRAM; needs ~24 GB VRAM
for full 262K context, ~12–16 GB for 32K context.

### Abliterated variants
"-abliterated" = refusal direction removed (uncensored).
Same architecture, same quant, different safety behavior.
