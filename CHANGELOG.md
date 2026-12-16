# Changelog

All notable changes to **Strata AVX Installer** will be documented in this file.

The format is loosely based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

---

## [v2026.12.0001] - 2026-12-16

### 🆕 First Release

* **Strata AVX Installer** — automated Windows setup of the [Strata](https://github.com/Niko1221/Strata) inference engine for CPUs with AVX but without AVX2. Builds the `q4_lite` engine with `STRATA_ISA_FLOOR=avx` and NVIDIA CUDA, downloads and prepares Qwen4-35B-A3B GGUF models, writes run configurations, creates desktop shortcuts and adds a notification-area (tray) menu.

### ✨ Features

* **Model database loaded from `data/gguf-llms-latest.md`** — models can be added without a new installer release; a built-in two-model list is the offline fallback.
* **Universal Intel style screens** — 7-screen installer flow with `[PASS]` / `[WARN]` / `[FAIL]` / `[ .. ]` status lines, self-hash verification and credits screen.
* **Launcher rewritten as `launch.ps1`** — colour-coded loading progress and a readiness box with the Chat and API endpoints.
* **Tray menu** — start/stop a model (a running one is closed first), live status (`[MODEL]`, `[CHAT]`, `[API]`, `[CONTEXT]`, `[IMAGES]`, `[WEB]`, `[FILES]`), benchmark, Startup with Windows. Skip it with `-NoTray`.
* **Context window** — own screen (7 screens in total); choices from 64K to 1M or a custom value; applies to all installed models and can be changed later in the tray menu `[CONTEXT]` (a running model is closed and reloaded).
* **Benchmark** — `Run LLM Benchmark` in the tray menu runs `strata_benchmark.py`; the script is downloaded from `data/strata_benchmark.py` (the built-in copy is the offline fallback).
* **Update** — `Update Strata AVX` (or `-Update`) reinstalls into the same folder with the installed models and the newest Strata release, without prompts; at the end it asks whether to delete the previous build folder(s).
* **Picture reader** — the engine package is taken from the release assets (newest cuda13 build), with `engines_from` release as fallback; earlier build folders are reused.
* **Remove installed models** — deletes model, pack, config, log and shortcut.
* **About / Support** — sorted support list, Buy Me a Coffee preselected.

### 🔧 Technical Improvements

* **`-Model` accepts a Hugging Face URL** — installs that repository as a custom model.
* **Model list** — author and date moved to the title line; installed models marked green; tray model entries carry a tag (`[1]`, `[2]`… database number; `[A]`, `[B]`… models outside the list).
* **Resumable downloads** — size and SHA-256 verified against Hugging Face metadata; identical files stored once under `_shared` and hard-linked into model folders.
* **`hardware.json`** — written for the benchmark (Strata version + model); the benchmark falls back to the version in the build folder name.
* **`[S]` skip models** — prepares Strata AVX (engine, tools, tray) without models; add models later by running the installer again or via `Configure Strata AVX`.
* **Disk space check** — screen 3 checks the space for the chosen models and asks again when it does not fit.

### 🩹 Bugfix

* **Fixed: duplicate `-Debug` switch** — `-Debug` is handled via the common parameter (`DebugPreference`), fixing the "parameter defined multiple times" error.
* **Fixed: existing model files that differ from the current Hugging Face file** — kept with a warning instead of aborting (Strata pins an older revision).
* **Fixed: models whose list entry has no picture file** — get the default `mmproj-BF16.gguf`.
* **Fixed: a file already on disk with the same SHA-256 under another name** — linked instead of downloaded again (shard 2 of another quant).
* **Fixed: missing Hugging Face icon** — the file in the repository is `hugging-face.ico`.
* **Fixed: clipped buttons of the "Remove installed models" window.**
* **Fixed: `stars-graph.py` date-axis tick bug** — `FixedLocator` is in `matplotlib.ticker`, not `matplotlib.dates`; the branch runs only when the first star is less than 32 days old.

### 📊 Real-World Validation

* Maintainer test platform: ASUS P9X79 Pro (Intel X79), Intel Xeon E5-1680 v2 (AVX), 32 GB RAM, RTX 4070 Ti 12 GB, Windows 11. Strata v0.2.31, CUDA 13.5.
* All 8 database models install; a failing model aborts the run, including `-Model all`.
* Benchmark `strata_benchmark.py` 1.0.3, mode `quick`, 8k prompt: decode 124.8 t/s at 64K, 118.2 t/s at 128K, 110.7 t/s at 256K, 102.2 t/s at 384K, 106.7 t/s at 512K, 38.8 t/s at 1M.

### Notes

* **Scope:** only Qwen4-35B-A3B GGUF files work; `gate` and `up` expert tensors must use the same quantization type. NVIDIA CUDA only (`sm_75`+).
* **Known limitation:** some switches are lost when the script elevates itself (only `-Model`, `-Root`, `-StrataVersion`, `-CudaVersion`, `-Context`, `-Auto`, `-Update`, `-SkipVerify`, `-Debug` are passed on).
* **Known limitation:** Hugging Face folder URLs are rejected; vision is optional and depends on obtaining `strata-vision.exe`.

---

# Release Links
