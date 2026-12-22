<p align="left">
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇬🇧 English</a> |
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_PL.md">🇵🇱 Polski</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=de&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇩🇪 Deutsch</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=fr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇫🇷 Français</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=es&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇪🇸 Español</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=pt&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇧🇷 Português</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=nl&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇳🇱 Nederlands</a>
  <br>
  <a href="https://translate.google.com/translate?sl=en&tl=zh-CN&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇨🇳 中文</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ja&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇯🇵 日本語</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ko&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇰🇷 한국어</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=it&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇮🇹 Italiano</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=tr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇹🇷 Türkçe</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ar&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇸🇦 العربية</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=hi&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇮🇳 हिन्दी</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ru&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇷🇺 Русский</a>
</p>

# Strata Performance Run — Automated Benchmarking of Strata Engine Versions

**Version:** 1.0  
**Date:** 22 December 2026  
**Project:** [FirstEverTech/Strata-AVX-Installer](https://github.com/FirstEverTech/Strata-AVX-Installer)  
**Script:** `strata-performance-run.ps1`

## Purpose

Automate the built-in `strata_benchmark.py` (version 1.4.1) across **every built Strata version** on one machine. The script starts each engine build, runs the benchmark several times, stops the server, and produces a consolidated performance table (`strata-performance.md`) plus a detailed CSV with per-run statistics.

The scope contains **all Strata builds found** under the installation root (the `Strata-<version>-avx-<cuda|hip>-<x>` folders created by the installer). Each build is tested with the same reference run configuration, the same model, the same context window and the same benchmark procedure.

`LOCAL_LLM_BENCHMARK_1.4.1_EN.md` does **not** need to be updated. The performance runner drives the existing benchmark script and its schema 2 output; it does not change the benchmark protocol.

## What the script does

For each build folder found under `-Root` (default `C:\AI`), oldest version first:

1. **Starts the model** using the build's `launch.ps1` and a run config (`<ModelId>.json`), the same way the tray menu does.
2. **Waits** until the server answers on `/v1/models`.
3. **Runs `strata_benchmark.py`** `-Runs` times in a row with `--no-publish` (nothing is sent anywhere).
4. **Stops the server** and releases GPU memory.
5. After all builds are done, writes the **mean of the runs** of every version to:
   - `<Root>\Strata-data\files\strata-performance.md` — the same table as `data/strata-performance.md` in the repository (upload it by hand),
   - `<Root>\Strata-data\files\performance-run\details.csv` — every run, min, max and standard deviation.

The run can be **interrupted (Ctrl+C) and resumed**: finished runs are stored in `state.json` and are not repeated (use `-Fresh` to start over).

## Key design decisions

### One reference run config for all versions

Older builds often have **no** `<ModelId>.json` (it is written when a model is installed into that build folder), and configs of different builds could differ in their engine arguments. The script therefore takes the **newest build that has a config** as the reference and creates a test config for every build with only the build-specific fields replaced:

- `exe`, `cwd`, `log`, `lib_dirs`, `port`

Everything else — engine arguments, model, drafting, images, tools — is **identical for all versions**. The builds themselves are not modified; the test configs are written to `performance-run\configs`.

### Warm-up runs are discarded

The first runs after a model start are slower (file cache, GPU clocks). The script performs `-WarmupRuns` (default **2**) benchmark runs right after the model is ready and **discards** them before collecting the counted samples.

### Engine version detection

The engine version is read from `<exe> --version` (the installer prints the same line), with the build's `lib_dirs` temporarily added to `PATH`. This value is stored in the results table as **Strata Engine**.

### Hardware metadata

Before each benchmark run, `hardware.json` (next to the benchmark script) is updated with the Strata version, engine version, model ID and context window — the benchmark records the Strata version from it. The GPU name and driver version are read once via `nvidia-smi` and used for all builds.

## Runtime/API adapters

The performance runner does not talk to the API itself. It delegates every request to `strata_benchmark.py`, which already supports the adapters below. The runner only controls the server lifecycle (start, wait for ready, stop).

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

The performance runner tests **Strata builds only**. The other adapters are listed for reference: `strata_benchmark.py` can benchmark them, but the runner does not start or stop those servers.

## Requirements

- Python 3; the benchmark uses only the Python standard library.
- At least one Strata build folder (`Strata-<version>-avx-<cuda|hip>-<x>`) under `-Root`.
- A reference run config (`<ModelId>.json`) in the newest build that has one, or passed explicitly with `-Reference`.
- `strata_benchmark.py` in `<Root>\Strata-data\files\` (the installer copies it there).
- The model already installed in the Strata builds (the runner does not download, convert or load models).

The runner does not configure model loading, context size, GPU offload, CPU threads, KV cache or other inference settings. Those must be configured in the run config / runtime itself, exactly as the tray menu would.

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

The performance runner calls this procedure `-Runs` times per build and then computes the **mean of the runs** for the published table. Warm-up runs performed by the runner itself (`-WarmupRuns`, default 2) are discarded before the counted runs start; they are separate from the warm-up inside the benchmark.

## Running the performance runner

### Parameters

| Parameter | Default | Description |
|---|---|---|
| `-Root` | `C:\AI` | Installation root. |
| `-ModelId` | `qwen4-35b-a3b` | Model to test (id of the run config `<build>\<ModelId>.json`). |
| `-Runs` | `5` | Benchmark runs per version. |
| `-Mode` | `quick` | Benchmark mode passed as `--mode` (`quick` or `full`). |
| `-Versions` | all | Only these Strata versions, e.g. `-Versions 0.2.33,0.2.36.1`. |
| `-Port` | `8080` | Server port. |
| `-Benchmark` | `<Root>\Strata-data\files\strata_benchmark.py` | Path of the benchmark script. |
| `-ExpectedBenchmark` | `1.4.1` | Benchmark version the script was written for (a different one only gives a warning). |
| `-ReadyTimeoutMin` | `10` | Minutes to wait for a model to load. |
| `-Reference` | newest config | Run config used as the template for all versions. |
| `-WarmupRuns` | `2` | Benchmark runs made right after start and discarded. |
| `-CooldownSec` | `10` | Pause between two runs, seconds. |
| `-StopRunning` | — | Stop a model that already listens on the port. |
| `-Fresh` | — | Forget finished runs of the selected builds and measure them again. |
| `-DryRun` | — | Only list detected builds, check the benchmark and configs, then exit. |

### Strata (all builds)

```powershell
.\strata-performance-run.ps1
```

### Strata (selected versions, full mode, 3 runs)

```powershell
.\strata-performance-run.ps1 -Versions 0.2.33,0.2.36.1 -Mode full -Runs 3
```

### Strata (dry run)

```powershell
.\strata-performance-run.ps1 -DryRun
```

### Strata (specific reference config)

```powershell
.\strata-performance-run.ps1 -Reference C:\AI\Strata-0.2.36.1-avx-cuda-13.0\qwen4-35b-a3b.json
```

### Strata (stop a model already running on the port)

```powershell
.\strata-performance-run.ps1 -StopRunning
```

The default API adapter used by the runner is the Strata adapter of `strata_benchmark.py`. The runner passes `--port`, `--mode` and `--no-publish` to the benchmark; it does not pass `--runtime`, `--api-prefix` or `--model`, because the run config already describes the server.

## Engine timings and publication policy

The performance runner never publishes. It always calls `strata_benchmark.py` with `--no-publish`, and it does not send anything to GitHub Issue #1 or any other endpoint. The `submission.json` produced by the benchmark is kept locally in the benchmark folder.

A result is eligible for the performance table only when the benchmark returned both decode and prefill scores for the 8K test from engine-provided timings. The runner checks `results.json` for `score.decode_tps_8k` and `score.prefill_tps_8k`; a run without them is treated as failed and is not counted.

LM Studio's documented native v1 stats currently provide generation tokens/s and input token count, but no prompt-processing duration. The benchmark therefore records its available data locally and does not publish an incomplete 8K ranking result. The performance runner does not test LM Studio.

KoboldCpp, Jan and LocalAI expose OpenAI-compatible APIs, but the presence of OpenAI compatibility does not prove that their response contains llama.cpp's `timings` extension. If the selected release/backend omits those fields, the run is saved locally and publication is rejected. This is intentional; no synthetic prefill timing is inferred from TTFT or total request time.

Magnitude returns llama.cpp-style `timings` in the chat completion reply. When those fields are present, the run is eligible for publication under the same rules as llama.cpp. The performance runner does not test Magnitude.

## Output files

Each benchmark run creates a timestamped directory under `<Root>\Strata-data\files\benchmark-results\`, containing:

- `results.json` — complete result and per-run samples;
- `submission.json` — compact schema 2 payload for GitHub publication;
- `report.md` — human-readable report;
- `samples.csv` — per-request measurements.

A shared `history.csv` is appended in the output directory. The report includes runtime/API identity, the optional `cpu_kernels` value and, when supplied, the model-file SHA-256.

After all builds finish, the performance runner produces:

- **`strata-performance.md`** — the performance chart with one row per Strata version:
  - Strata Version, Strata Engine, Driver Version, GPU Runtime (CUDA x.y / ROCm), Decode 8k (t/s), Prefill 8k (t/s).
  - Values are the **mean of the runs**; `?` means not tested yet or incomplete.
  - The table is sorted newest version first.
  - The model line includes a link to the GGUF repository when the model is `qwen4-35b-a3b` (Qwen4 35B A3B IQ4_XS, 128K context).
- **`details.csv`** — per version: runtime, engine, driver, runs, decode mean/min/max/SD, prefill mean/min/max/SD, and the raw per-run values.
- **Console summary** — the same table, with a **spread** column (decode min–max and relative spread). A spread above 5% is flagged in yellow with "high spread, repeat".

The script also prints the benchmark folders path and the total time taken.

## GitHub publication and Apps Script

The performance runner does not publish. It uses `--no-publish` for every benchmark call, so `Code_1.1.1.gs` and the Issue #1 table are not touched.

Version 1.4.1 of the benchmark retains **schema 2** and the existing endpoint and table format in [Issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1). `Code_1.1.1.gs` does not need to be changed for this automation: it already accepts schema 2, engine name/version fields and engine-timed 8K scores.

The Apps Script continues to reject wall-clock-only or incomplete submissions. Additional fields such as `runtime_api`, `model_sha256`, `api_prefix` and `cpu_kernels` are included in local result files; the current public table does not display them.

## Interpretation and limitations

This is a **runtime-level comparison of Strata engine versions**, not a pure ISA comparison. Different Strata builds may use different compiler flags, kernels, CUDA/ROCm builds, chat templates, batching policies, cache implementations and default settings. A faster result does not by itself establish that AVX or AVX2 caused the difference.

For a meaningful comparison, keep the following constant where possible and record any differences:

- exact GGUF file and SHA-256;
- CPU, GPU, RAM, OS, driver and CUDA/ROCm versions;
- context window, GPU offload and CPU thread count;
- KV-cache types, Flash Attention, batch and micro-batch sizes;
- chat template, prompt text, sampling settings and reasoning mode.

The performance runner records the **engine version** (from `--version`), the **GPU driver** and the **GPU runtime** in the table, but it does not normalize for differences in compiler flags, kernels, CUDA builds, batching policies or cache implementations. A matching `--gpu-layers` number is not proof of equivalent offload across runtimes; the option is report metadata only.

When comparing builds with different CUDA targets (for example `cuda-13.0` vs `cuda-12.8`), note that the runner maps `lib_dirs` to the matching toolkit folder when one exists; otherwise it warns and keeps the reference libraries. That is a metadata difference, not a controlled variable.

Leave the PC idle while the script runs — other load lowers the results.

### AVX vs AVX2 comparison notes

A lower `STRATA_ISA_FLOOR` only lets an older CPU start the build; it does not guarantee that the AVX1 path is executed on an AVX2-capable host. The engine can still dispatch AVX2 kernels by default. Use `STRATA_FORCE_ISA=avx` when the goal is to actually execute the AVX1 path on an AVX2-capable CPU.

Do not combine `STRATA_PORTABLE=ON` with `STRATA_ISA_FLOOR=avx`; CMake rejects that combination.

Record the actual `CPU expert kernels: ...` line from the engine log for every run and pass it to the benchmark with `--cpu-kernels`. A run without that line cannot be used to claim an ISA effect, because the executed path is unknown. The performance runner does not pass `--cpu-kernels`; if you need that field, add it to the benchmark call or run `strata_benchmark.py` manually.

For native pack runs, use `--spec 2` or higher. The native pack rejects `--spec 0` before loading.

The API must reach ready within a documented time window; otherwise the run is a startup failure, not a throughput result. The performance runner treats a model that does not become ready within `-ReadyTimeoutMin` as a skipped version and prints the last lines of its server log.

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
*Performance runner version: 1.0 (22 December 2026)*