# GPT-Generated Unified Format (GGUF) LLMs Latest

Latest Update = 2026-12-06

## Models

| No. | Model | ID | Quant | Size | Params | Context (file) | Publisher | Files | Date |
|-----|-------|----|-------|------|--------|----------------|-----------|-------|------|
| 1 | [Qwen4 35B A3B (IQ4_XS)](https://artificialanalysis.ai/models/qwen4-35b-a3b) | qwen4-35b-a3b | UD-IQ4_XS | 32.0 GB | 35B (3B active) | 262K | [unsloth](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/tree/main/UD-IQ4_XS) | 2 | 2026-12-03 |
| 2 | [Qwen4 35B A3B Abliterated (IQ4_XS)](https://artificialanalysis.ai/models/qwen4-35b-a3b) | qwen4-35b-a3b-abliterated | UD-IQ4_XS | 32.0 GB | 35B (3B active) | 262K | [SC117](https://huggingface.co/SC117/Qwen4-35B-A3B-abliterated-UD-GGUF/tree/main/UD-IQ4_XS) | 2 | 2026-12-04 |

## Download Links

### qwen4-35b-a3b
- [Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf)
- [Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf)

### qwen4-35b-a3b-abliterated
- [Qwen4-35B-A3B-abliterated-UD-IQ4_XS-00001-of-00002.gguf](https://huggingface.co/SC117/Qwen4-35B-A3B-abliterated-UD-GGUF/resolve/main/UD-IQ4_XS/Qwen4-35B-A3B-abliterated-UD-IQ4_XS-00001-of-00002.gguf)
- [Qwen4-35B-A3B-abliterated-UD-IQ4_XS-00002-of-00002.gguf](https://huggingface.co/SC117/Qwen4-35B-A3B-abliterated-UD-GGUF/resolve/main/UD-IQ4_XS/Qwen4-35B-A3B-abliterated-UD-IQ4_XS-00002-of-00002.gguf)

## Explanatory Notes

### Why split files?
GGUF files >~10 GB are often split into `-00001-of-000NN` parts.
Both parts must be downloaded into the SAME folder — llama.cpp / LM Studio
auto-joins them by filename convention.

### Context window: file vs. model card
`Context (file)` = natywny context zapisany w tym pliku GGUF (262K for Qwen4 35B A3B).
The model card on Artificial Analysis lists a **maximum** context of **984k** tokens.
llama.cpp can extend the file's context via RoPE scaling (`--rope-scaling`), but
that is a runtime modification — not a guaranteed value of the file itself.
Always treat `Context (file)` as the safe default.

### Quant naming
`UD-IQ4_XS` = Unsloth Dynamic, IQ4_XS quantization (4-bit, ~4.5 bpw,
extra-small). Good balance of quality vs. VRAM; needs ~24 GB VRAM
for full 262K context, ~12–16 GB for 32K context.

### Abliterated variants
"-abliterated" = refusal direction removed (uncensored).
Same architecture, same quant, different safety behavior.

### No. / ID
`No.` = display order; **1 = default** (the one scripts should pick if no ID is given).
`ID` = stable slug used by scripts; never change it across updates.
