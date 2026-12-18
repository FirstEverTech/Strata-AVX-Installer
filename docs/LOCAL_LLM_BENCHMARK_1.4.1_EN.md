<p align="left">
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md">🇬🇧 English</a> |
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_PL.md">🇵🇱 Polski</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=de&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md">🇩🇪 Deutsch</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=fr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md">🇫🇷 Français</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=es&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md">🇪🇸 Español</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=pt&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md">🇧🇷 Português</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=nl&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md">🇳🇱 Nederlands</a>
  <br>
  <a href="https://translate.google.com/translate?sl=en&tl=zh-CN&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md">🇨🇳 中文</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ja&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md">🇯🇵 日本語</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ko&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md">🇰🇷 한국어</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=it&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md">🇮🇹 Italiano</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=tr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md">🇹🇷 Türkçe</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ar&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md">🇸🇦 العربية</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=hi&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md">🇮🇳 हिन्दी</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ru&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md">🇷🇺 Русский</a>
</p>

# Local LLM Benchmark 1.4.1 — multi-runtime benchmark

**Version:** 1.4.1  
**Date:** 18 December 2026  
**Project:** [FirstEverTech/Strata-AVX-Installer](https://github.com/FirstEverTech/Strata-AVX-Installer)  
**Results:** [GitHub Issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1)

## Purpose

Benchmark the same local GGUF model through different inference runtimes using one test procedure. Version 1.4.1 extends the 1.4.0 benchmark with a `--cpu-kernels` metadata field and protocol clarifications for AVX vs AVX2 comparisons, and keeps the existing GitHub publication format.

The scope contains **eight runtimes** (seven alternatives to Strata):

1. Strata
2. llama.cpp
3. LM Studio
4. Ollama
5. KoboldCpp
6. Jan
7. LocalAI
8. Magnitude

GGUF support does not guarantee that every architecture, model revision or quantization is supported by every runtime. Each exact model file must be tested in the target runtime before a benchmark run.

## Runtime/API adapters

| Runtime | API used by the benchmark | Timing data |
|---|---|---|
| Strata | OpenAI-compatible `/v1/models`, `/v1/chat/completions`; optional `/props` | Uses the response `timings` object when returned. |
| llama.cpp | OpenAI-compatible API | Uses `timings.prompt_per_second` and `timings.predicted_per_second`. |
| KoboldCpp | OpenAI-compatible `/v1/` API | Uses llama.cpp-style `timings` only if the running build returns them. This must be verified on the tested release. |
| Jan | OpenAI-compatible `/v1/` API | Uses llama.cpp-style `timings` only if the running build returns them. This must be verified on the tested release. |
| LocalAI | OpenAI-compatible API | Uses engine timing fields only if the selected backend returns them. API compatibility alone does not guarantee timing availability. |
| Magnitude | OpenAI-compatible API under `/inference/v1/` | Uses llama.cpp-style `timings` returned in the chat completion reply. Requires `--api-prefix /inference`. |
| Ollama | Native `/api/tags` and `/api/chat` | Uses `prompt_eval_count`, `prompt_eval_duration`, `eval_count` and `eval_duration` (nanoseconds). |
| LM Studio | Native REST `/api/v1/models` and `/api/v1/chat` | Exposes input/output token counts and generation tokens/s. The documented `stats` object does not expose prompt-processing duration; prefill t/s is therefore unavailable. |

The native LM Studio v1 API is documented for LM Studio 0.4.0 and newer. Its generation speed can be recorded locally, but the run cannot be published to the Issue #1 ranking table unless a future API version exposes the required prefill timing as well.

Magnitude exposes its OpenAI-compatible API under the `/inference` path prefix (for example `http://127.0.0.1:10100/inference/v1/models`). Pass `--api-prefix /inference` when benchmarking it. The model ID is returned by `/inference/v1/models` and can be selected explicitly with `--model`.

## Requirements

- Python 3; the benchmark uses only the Python standard library.
- A local inference server with the target GGUF model already loaded.
- A supported API endpoint reachable from the benchmark host.
- For public submission: engine-provided timing data for both 8K prefill and decode.

The benchmark does not download, convert or load models. Model loading, context size, GPU offload, CPU threads, KV cache and other inference settings must be configured in the runtime itself.

For Ollama, the benchmark forces `num_ctx` in the chat request to at least `32768 + 96 + 64` tokens so the 8K and 32K prompts are not silently truncated by Ollama's default 4096-token context. For LM Studio, the configured `context_length` of the loaded instance is passed in the request when available.

## Test procedure

| Mode | Prompt sizes | Runs per size |
|---|---|---|
| `quick` | 1K and 8K tokens | 2 cold + 2 warm |
| `full` | 1K, 8K and 32K tokens | 3 cold + 3 warm |

Each request uses temperature 0 and requests up to 96 generated tokens. The benchmark performs a warm-up and token-count calibration before collecting samples. The prompt text is generated deterministically apart from a per-run nonce.

- **Cold runs:** each run uses a fresh nonce and therefore a new prompt, so prompt-cache reuse is avoided as far as the runtime allows.
- **Warm runs:** repeat the last cold prompt to measure the runtime's prompt-cache behaviour and decode throughput.
- **Prefill score:** calculated from cold-run engine timings; warm prefill values are not used for the score.
- **Decode score:** median across valid cold and warm runs.
- **Ranking key:** decode t/s and prefill t/s at the 8K prompt size.

The benchmark records actual prompt token counts returned by the runtime. Different chat templates or runtime-side prompt wrappers can change token counts even when the user prompt text is identical. Therefore, record the runtime and model configuration and do not assume tokenization is identical across products.

## Running the benchmark

The default API adapter is OpenAI-compatible. Use `--runtime` to select the native adapter where required, `--api-prefix` for servers that expose the API under a path prefix (Magnitude), and `--model` to select a specific model when the server lists more than one.

### Strata

```powershell
py -3 .\strata_benchmark.py --runtime strata --host 127.0.0.1 --port 8080 --mode quick --no-publish
```

### llama.cpp

```powershell
py -3 .\strata_benchmark.py --runtime llama.cpp --host 127.0.0.1 --port 8080 --mode quick --no-publish --engine-version bXXXX
```

### LM Studio

```powershell
py -3 .\strata_benchmark.py --runtime lm-studio --host 127.0.0.1 --port 1234 --mode quick --no-publish
```

### Ollama

```powershell
py -3 .\strata_benchmark.py --runtime ollama --host 127.0.0.1 --port 11434 --mode quick --no-publish
```

If Ollama has more than one model downloaded, select the loaded one explicitly:

```powershell
py -3 .\strata_benchmark.py --runtime ollama --host 127.0.0.1 --port 11434 --model qwen2.5:14b --mode quick --no-publish
```

The benchmark forces `num_ctx` to at least 32K+96+64 tokens, so the 8K and 32K prompts are not truncated by Ollama's default 4096-token context.

### KoboldCpp

```powershell
py -3 .\strata_benchmark.py --runtime koboldcpp --host 127.0.0.1 --port 5001 --mode quick --no-publish --engine-version YOUR_VERSION
```

### Jan

```powershell
py -3 .\strata_benchmark.py --runtime jan --host 127.0.0.1 --port 1337 --mode quick --no-publish --engine-version YOUR_VERSION
```

### LocalAI

```powershell
py -3 .\strata_benchmark.py --runtime localai --host 127.0.0.1 --port 8080 --mode quick --no-publish --engine-version YOUR_VERSION
```

### Magnitude

Magnitude exposes the OpenAI-compatible API under `/inference`. Pass `--api-prefix /inference`:

```powershell
py -3 .\strata_benchmark.py --host 127.0.0.1 --port 10100 `
    --api-prefix /inference --runtime auto `
    --engine-name Magnitude --engine-version local `
    --mode quick --no-publish
```

If the server lists more than one model, select it with `--model`. The model ID is returned by `http://127.0.0.1:10100/inference/v1/models`.

```powershell
py -3 .\strata_benchmark.py --host 127.0.0.1 --port 10100 `
    --api-prefix /inference --model local:qwen4-35b-a3b-iq4_xs:177c4638b254 `
    --engine-name Magnitude --engine-version local `
    --mode quick --no-publish
```

If authentication is enabled, add `--api-key YOUR_KEY`. The script reads `LOCAL_LLM_API_KEY` first and falls back to `STRATA_API_KEY`; alternatively, pass `--api-key` explicitly.

To record the exact GGUF file identity, use either:

```powershell
py -3 .\strata_benchmark.py --runtime llama.cpp --model-file "D:\Models\model.gguf" --no-publish
```

or provide a precomputed SHA-256:

```powershell
Get-FileHash "D:\Models\model.gguf" -Algorithm SHA256
py -3 .\strata_benchmark.py --runtime llama.cpp --model-sha256 YOUR_64_CHARACTER_SHA256 --no-publish
```

`--gpu-layers` records a value in the report; it **does not configure GPU offload**. Set offload in the runtime's own launch parameters or model settings.

To record the actual CPU kernel path reported by the engine, pass `--cpu-kernels`:

```powershell
py -3 .\strata_benchmark.py --runtime strata --cpu-kernels "AVX-2" --no-publish
```

`--cpu-kernels` is metadata only; the script does not read engine logs. The value comes from the `CPU expert kernels: ...` line in the engine log and is stored in the result and shown in the report.

## Engine timings and publication policy

The benchmark saves local results even when a runtime does not expose engine timings. Wall-clock measurements include HTTP/API overhead and must not be mixed with engine-clock results.

A result is eligible for publication only when:

- the 8K test has both decode and prefill scores;
- all measured samples use engine-provided timings (not wall-clock fallback);
- the endpoint accepts the existing schema 2 payload.

LM Studio's documented native v1 stats currently provide generation tokens/s and input token count, but no prompt-processing duration. The benchmark therefore records its available data locally and does not publish an incomplete 8K ranking result.

KoboldCpp, Jan and LocalAI expose OpenAI-compatible APIs, but the presence of OpenAI compatibility does not prove that their response contains llama.cpp's `timings` extension. If the selected release/backend omits those fields, the run is saved locally and publication is rejected. This is intentional; no synthetic prefill timing is inferred from TTFT or total request time.

Magnitude returns llama.cpp-style `timings` in the chat completion reply. When those fields are present, the run is eligible for publication under the same rules as llama.cpp.

## Output files

Each run creates a timestamped directory containing:

- `results.json` — complete result and per-run samples;
- `submission.json` — compact schema 2 payload for GitHub publication;
- `report.md` — human-readable report;
- `samples.csv` — per-request measurements.

A shared `history.csv` is appended in the output directory. The report includes runtime/API identity, the optional `cpu_kernels` value and, when supplied, the model-file SHA-256.

## GitHub publication and Apps Script

Version 1.4.1 retains **schema 2** and the existing endpoint and table format in [Issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1). `Code_1.1.1.gs` does not need to be changed for this extension: it already accepts schema 2, engine name/version fields and engine-timed 8K scores.

The Apps Script continues to reject wall-clock-only or incomplete submissions. Additional fields such as `runtime_api`, `model_sha256`, `api_prefix` and `cpu_kernels` are included in local result files; the current public table does not display them.

## Interpretation and limitations

This is a runtime-level comparison, not a pure ISA comparison. Different runtimes may use different compiler flags, kernels, CUDA builds, chat templates, batching policies, cache implementations and default settings. A faster result does not by itself establish that AVX or AVX2 caused the difference.

For a meaningful comparison, keep the following constant where possible and record any differences:

- exact GGUF file and SHA-256;
- CPU, GPU, RAM, OS, driver and CUDA/backend versions;
- context window, GPU offload and CPU thread count;
- KV-cache types, Flash Attention, batch and micro-batch sizes;
- chat template, prompt text, sampling settings and reasoning mode.

A matching `--gpu-layers` number is not proof of equivalent offload across runtimes. The option is report metadata only.

When comparing Magnitude against Strata or llama.cpp, note that Magnitude may use a different backend, kernel compilation path and speculative-decoding configuration. The benchmark measures whatever the running server reports; it does not normalise for these differences.

### AVX vs AVX2 comparison notes

A lower `STRATA_ISA_FLOOR` only lets an older CPU start the build; it does not guarantee that the AVX1 path is executed on an AVX2-capable host. The engine can still dispatch AVX2 kernels by default. Use `STRATA_FORCE_ISA=avx` when the goal is to actually execute the AVX1 path on an AVX2-capable CPU.

Do not combine `STRATA_PORTABLE=ON` with `STRATA_ISA_FLOOR=avx`; CMake rejects that combination.

Record the actual `CPU expert kernels: ...` line from the engine log for every run and pass it to the benchmark with `--cpu-kernels`. A run without that line cannot be used to claim an ISA effect, because the executed path is unknown.

For native pack runs, use `--spec 2` or higher. The native pack rejects `--spec 0` before loading.

The API must reach ready within a documented time window; otherwise the run is a startup failure, not a throughput result. Report startup failures separately from throughput results.

## API references

- [Strata AVX Installer](https://github.com/FirstEverTech/Strata-AVX-Installer)
- [llama.cpp server API and timing fields](https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md)
- [LM Studio REST API](https://lmstudio.ai/docs/developer/rest)
- [Ollama API timing fields](https://github.com/ollama/ollama/blob/main/docs/api/usage.mdx)
- [KoboldCpp API overview](https://koboldcpp.net/docs/api/overview/)
- [Jan Local API Server](https://docs.jan.ai/desktop/api-server)
- [LocalAI API and GGUF backends](https://localai.io/docs/faq/)
- [Magnitude](https://github.com/FirstEverTech/Strata-AVX-Installer) — local inference server exposing an OpenAI-compatible API under `/inference/v1/`

---

*Author: Marcin Grygiel / FirstEverTech*  
*Benchmark version: 1.4.1 (18 December 2026)*