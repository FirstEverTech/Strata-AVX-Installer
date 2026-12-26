<p align="left">
  <a href="README.md">🇬🇧 English</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=pl&u=https://github.com/FirstEverTech/Strata-AVX-Installer">🇵🇱 Polski</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=de&u=https://github.com/FirstEverTech/Strata-AVX-Installer">🇩🇪 Deutsch</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=fr&u=https://github.com/FirstEverTech/Strata-AVX-Installer">🇫🇷 Français</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=es&u=https://github.com/FirstEverTech/Strata-AVX-Installer">🇪🇸 Español</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=pt&u=https://github.com/FirstEverTech/Strata-AVX-Installer">🇧🇷 Português</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=nl&u=https://github.com/FirstEverTech/Strata-AVX-Installer">🇳🇱 Nederlands</a>
  <br>
  <a href="https://translate.google.com/translate?sl=en&tl=zh-CN&u=https://github.com/FirstEverTech/Strata-AVX-Installer">🇨🇳 中文</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ja&u=https://github.com/FirstEverTech/Strata-AVX-Installer">🇯🇵 日本語</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ko&u=https://github.com/FirstEverTech/Strata-AVX-Installer">🇰🇷 한국어</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=it&u=https://github.com/FirstEverTech/Strata-AVX-Installer">🇮🇹 Italiano</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=tr&u=https://github.com/FirstEverTech/Strata-AVX-Installer">🇹🇷 Türkçe</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ar&u=https://github.com/FirstEverTech/Strata-AVX-Installer">🇸🇦 العربية</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=hi&u=https://github.com/FirstEverTech/Strata-AVX-Installer">🇮🇳 हिन्दी</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ru&u=https://github.com/FirstEverTech/Strata-AVX-Installer">🇷🇺 Русский</a>
</p>

<a id="top"></a>
# 🚀 **Strata AVX Installer**

[![Version](https://img.shields.io/badge/Version-2026.12.0004-red?style=flat-square)](https://github.com/FirstEverTech/Strata-AVX-Installer/releases)[![Windows](https://img.shields.io/badge/Windows-10%2F11-blue?style=flat-square&color=blueviolet)](https://www.microsoft.com/windows)[![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blueviolet?style=flat-square)](https://learn.microsoft.com/en-us/powershell/)[![GPU](https://img.shields.io/badge/GPU-NVIDIA%20CUDA-76B900?style=flat-square&logo=nvidia)](https://developer.nvidia.com/cuda-toolkit)[![Downloads](https://img.shields.io/github/downloads/FirstEverTech/Strata-AVX-Installer/total?style=flat-square&color=gold&label=Downloads)](https://github.com/FirstEverTech/Strata-AVX-Installer/releases)[![GitHub Stars](https://img.shields.io/github/stars/FirstEverTech/Strata-AVX-Installer?style=flat-square&color=gold&label=Stars)](https://github.com/FirstEverTech/Strata-AVX-Installer)  
[![CPU](https://img.shields.io/badge/CPU-AVX-orange?style=flat-square)](#system-requirements)[![Models](https://img.shields.io/badge/Models-GGUF-informational?style=flat-square)](https://huggingface.co/)[![License](https://img.shields.io/badge/License-MIT-0056b3?style=flat-square)](LICENSE.txt)[![PS Gallery Version](https://img.shields.io/powershellgallery/v/strata-avx-installer?style=flat-square&label=PowerShell+Gallery)](https://www.powershellgallery.com/packages/strata-avx-installer)[![VirusTotal](https://img.shields.io/badge/VirusTotal-Pending-008631?style=flat-square)](https://www.virustotal.com/)<!-- TODO: Replace with exact VirusTotal scan URL/badge once SFX EXE is uploaded -->[![Issues](https://img.shields.io/github/issues/FirstEverTech/Strata-AVX-Installer?style=flat-square&label=Issues)](https://github.com/FirstEverTech/Strata-AVX-Installer/issues)

<a href="https://github.com/FirstEverTech">
  <img width="600" alt="Strata AVX Installer" title="Strata AVX Installer"
       src="https://github.com/FirstEverTech/FirstEverTech/blob/main/Images/Strata_AVX.png?raw=true" />
</a>

## 🔧 Run Local AI on AVX CPUs — No AVX2 Required

**Strata AVX Installer** automates the Windows setup of the [Strata inference engine](https://github.com/Niko1221/Strata), compiling its `q4_lite` engine with `STRATA_ISA_FLOOR=avx` and NVIDIA CUDA. It downloads and prepares Qwen4-35B-A3B GGUF models, writes run configurations, creates desktop shortcuts and adds a notification-area (tray) menu.

The goal is local inference on systems whose CPUs support **AVX but not AVX2**, without assembling the build environment by hand.

The model list is loaded from [`data/gguf-llms-latest.md`](data/gguf-llms-latest.md), so models can be added without a new installer release. The engine geometry `q4_lite` is fixed at compile time: **only Qwen4-35B-A3B (`qwen4exp`) GGUF files work**.

This project was built through a pragmatic collaboration between human expertise and AI-assisted tooling.

### Why This Tool Exists

Many current inference binaries target newer CPU instruction sets. Older but still capable workstations and enthusiast systems may have AVX, substantial system memory and a modern NVIDIA GPU, but lack AVX2.

This installer builds Strata locally with an AVX instruction-set floor and enables CUDA acceleration for supported NVIDIA GPUs.

> **Important:** AVX compatibility does not mean that every CPU-only operation is accelerated. CPU-side work, memory bandwidth, PCIe transfer speed, available RAM and GPU VRAM all affect performance. Upstream Strata labels the older-CPU build experimental.

---

For detailed comparison articles and technical notes, see:  
→ **[Strata AVX vs Magnitude: Head-to-Head on Identical Hardware (EN)](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md)**  
→ **[Strata AVX vs Magnitude: bezpośrednie porównanie na identycznym sprzęcie (PL)](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md)**  
→ **[Benchmark Results & Community Submissions (#1)](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1)**  
→ **[Test: Does AVX2 matter for local LLM inference?
 (#2)](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/2)**

👉 [Share your feedback or report an issue!](https://github.com/FirstEverTech/Strata-AVX-Installer/issues)

---

## 📰 Latest News

<sub>Short updates from the project — newest first.</sub>

### 🆕 26 Dec 2026 - NemoChonk AVX1 kernel: 7.2× faster decode on CPUs without AVX2

NemoChonk (Mistral 5) was leaving significant CPU performance on the table when running on older AVX-only processors. Although Strata reported selecting its AVX1 execution path, GGUF IQ quantization formats were actually falling back to scalar computation because the corresponding AVX1 vector kernels were missing.

I implemented a dedicated AVX1 IQ kernel for the NemoChonk (`ncx`) engine, translating the existing AVX2 implementation while preserving its arithmetic. The solution uses pairs of 128-bit integer operations instead of AVX2's 256-bit integer instructions, eliminating the AVX2, FMA and F16C requirements.

The results on the reference machine (`Xeon E5-1680 v2`, AVX-only + `RTX 4070 Ti` + `32 GB RAM`) using `NemoChonk-Nano-95B-A7B-Preview-GSQ-RCO-IQ2_XXS`:

| **Metric** | **Scalar** | **AVX1 Kernel** | **Improvement** |
| ---------- | ---------- | -------------- | --------------- |
| Decode 1K | 4.0 t/s | **30.9 t/s** | **7.7×** |
| Decode 8K | 3.9 t/s | **27.9 t/s** | **7.2×** |
| Prefill 1K | 1273.6 t/s | 1316.2 t/s | +3% |
| Prefill 8K | 1634.0 t/s | 1768.2 t/s | +8% |
| Benchmark time | 207 s | **42 s** | **4.9× shorter** |

The kernel covers IQ1_S, IQ1_M, IQ2_XXS, IQ2_XS, IQ2_S, IQ3_XXS, IQ3_S, IQ4_XS, Q4_K and Q8_0. It also skips zero activation chunks, reducing unnecessary CPU work.

Correctness was checked against both the scalar implementation and the AVX2 kernel using random inputs, dense and sparse activations, and multiple batch sizes. The AVX1 implementation closely matches AVX2, with relative L2 differences generally around 10⁻⁷.

[![Strata AVX1 NemoChonk Kernel](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/News_NemoChonk_AVX1.png)](https://github.com/FirstEverTech/Strata-AVX-Installer)

This is not a general 7× improvement for every model or CPU. The benchmark covers one reference PC and one quick run per configuration. The improvement applies specifically to NemoChonk's `ncx` CPU expert execution path; the Qwen4 engine already has AVX1 kernels and does not benefit from this addition.

The important result: older AVX-only CPUs can now execute these NemoChonk IQ kernels using vectorized integer operations instead of falling back to scalar code.

Full technical write-up: [English](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_EN.md) · [Polish](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_PL.md).

Raw benchmark data and community results → [Issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1)

### 🆕 17 Dec 2026 - Head-to-head: Strata AVX vs Magnitude on identical hardware

A user on the upstream Strata tracker noted that Magnitude needs zero compilation and “just works.” Fair point — so I installed Magnitude 0.3.36 on the exact same rig running Strata AVX (`Xeon E5-1680 v2`, AVX-only + `RTX 4070 Ti` + `32 GB DDR3`) and tested the identical `Qwen4-35B-A3B (UD-IQ4_XS)` model at 128K context (8K benchmark prompt, same benchmark on both: `strata_benchmark.py` v1.2.1, mode quick, 4 runs, tool *Score*):

| Metric | Strata 0.2.33 | Magnitude 0.3.36 | Advantage |
|---|---:|---:|---:|
| Decode | **122.2 t/s** | 33.7 t/s | **3.63×** |
| Prefill | **3867.3 t/s** | 1781.0 t/s | **2.17×** |

In three live chat prompts (one run each) the per-token decode speed ratio was **3.53×, 1.71× and 2.00×** (Strata 63.2–77.9 t/s, Magnitude 20–39 t/s). For a simple “Hi!” the reasoning phase took **0.3 s** on Strata versus **5.2 s** on Magnitude. Total times for the two longer prompts differed by ≈7× and ≈5.9×, partly because Magnitude generated 2.4–4.1× more tokens. Live decode speeds do not match the synthetic benchmark. Single system, one run per live prompt: figures are indicative; the full write-up lists what was and was not recorded.

[![Strata AVX vs Magnitude](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/News_Benchmark.jpg)](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md)

Magnitude wins on pure convenience (download → run). Strata was faster in every measurement on this system when compiled specifically for AVX + CUDA — which is exactly why this installer exists. Full write-up: [English](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md) · [Polish](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md). Raw data & community results → [Issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1)

---

## 💖 Support This Project

**Strata AVX Installer** is free and open-source — maintained by a single developer.  
The model database requires constant updates, compatibility testing across hardware generations is ongoing, and new features are always in development.

[![Patreon](https://img.shields.io/badge/Patreon-Patron-F96854?style=for-the-badge&logo=patreon)](https://www.patreon.com/c/firstevertech/membership)[![GitHub Sponsors](https://img.shields.io/badge/GitHub-Sponsor-EA4AAA?style=for-the-badge&logo=githubsponsors)](https://github.com/sponsors/FirstEverTech)[![PayPal](https://img.shields.io/badge/PayPal-Donate-00457C?style=for-the-badge&logo=paypal)](https://www.paypal.com/donate/?hosted_button_id=48VGDSCNJAPTJ)[![Buy Me a Coffee](https://img.shields.io/badge/Coffee-Donate-FFDD00?style=for-the-badge&logo=buymeacoffee)](https://buymeacoffee.com/firstevertech)[![Ko-fi](https://img.shields.io/badge/Ko--fi-Donate-FF5E5B?style=for-the-badge&logo=kofi)](https://ko-fi.com/firstever)

If this tool saved you time, improved device identification, or helped keep older hardware running — consider supporting development. 🎯 **[Follow on Patreon for free](https://www.patreon.com/FirstEverTech)** — stay updated on new releases and development progress.  

## 🏢 Sponsors
*No sponsors yet — [be the first and add your company ad!](https://www.patreon.com/c/firstevertech/membership)*

## ❤️ Supporters

A huge thank you to all our supporters – your contributions make a real difference.  
Your name could be here too. Every bit helps cover development costs and ensures these tools continue to improve.
<!-- SUPPORTERS_START -->
- *(supporters list in profile repository)*
<!-- SUPPORTERS_END -->

## ⭐ Stars
If this project helped you, please click the "Star" button at the top of this page on GitHub.  

![Star History](assets/stars-graph.svg)

## 💼 Career Opportunity

> [!TIP]
> **I specialize in Windows deployment, driver automation, hardware compatibility, Microsoft technologies, infrastructure analysis, and custom IT tooling. If your organization faces automation, deployment, device management, or driver management challenges, let's discuss how I can help.**
>
> 🔗 **Business Contact:** [firstever.tech/contact](https://www.firstever.tech/contact)  
> 🔗 **LinkedIn Profile:** [linkedin.com/in/marcin-grygiel](https://www.linkedin.com/in/marcin-grygiel)

---

<a id="table_of_contents"></a>
## 📑 **1. Table of Contents**

1. [**Table of Contents**](#table_of_contents)  
2. [**Project Status**](#project-status)  
   2.1 [Release Highlights](#release-highlights)  
3. [**Key Features**](#key-features)  
   3.1 [Automated Build Environment](#automated-build-environment)  
   3.2 [AVX-Only Engine Build](#avx-only-engine-build)  
   3.3 [Model Download and Preparation](#model-download-and-preparation)  
   3.4 [Launcher and Shortcuts](#dedicated-launcher)  
   3.5 [Tray Menu](#tray-menu)  
   3.6 [Context Window](#context-window)  
   3.7 [Benchmark](#benchmark)  
   3.8 [Update](#update)  
   3.9 [Resumable Setup](#resumable-setup)  
4. [**Application Overview**](#application-overview)  
5. [**System Requirements**](#system-requirements)  
   5.1 [Hardware and Software](#hardware-and-software)  
   5.2 [GPU Backend Support (NVIDIA Only)](#gpu-backend-support-nvidia-only)  
   5.3 [AVX and AVX2](#avx-and-avx2)  
   5.4 [Memory and Storage Notes](#memory-and-storage-notes)  
6. [**Quick Start**](#quick-start)  
   6.1 [Method 1: SFX Executable (Recommended)](#method-1-sfx-executable-recommended)  
   6.2 [Method 2: PowerShell Direct](#method-2-powershell-direct)  
   6.3 [Method 3: PowerShell Gallery](#method-3-powershell-gallery)  
   6.4 [Model Selection Examples](#model-selection-examples)  
7. [**Command-Line Options**](#command-line-options)  
8. [**How It Works**](#how-it-works)  
   8.1 [Security Checks](#security-checks)  
   8.2 [Hardware Pre-Check](#hardware-pre-check)  
   8.3 [Dependency Detection](#dependency-detection)  
   8.4 [Strata Source and Engine](#strata-source-and-engine)  
   8.5 [Python Environment and Picture Reader](#python-environment-and-model-tools)  
   8.6 [Model Acquisition and Preparation](#model-acquisition-and-preparation)  
   8.7 [Runtime Configuration](#runtime-configuration)  
   8.8 [Launch](#launch)  
9. [**Installation Layout**](#installation-layout)  
10. [**Release Structure**](#release-structure)  
    10.1 [Release Assets](#release-assets)  
    10.2 [Repository Layout](#repository-layout)  
11. [**Performance**](#performance)  
    11.1 [Maintainer-Reported Result](#maintainer-reported-result)  
    11.2 [Context Size vs Speed](#context-vs-speed)  
12. [**Models**](#model-variants-explained)  
    12.1 [Model Database](#model-database)  
    12.2 [Reading the File Names](#reading-the-file-names)  
    12.3 [AVX1 Kernels](#avx1-kernels)  
    12.4 [Custom Models and Manual Download](#custom-models)  
13. [**Security and Verification**](#security-and-verification)  
14. [**Current Scope**](#current-scope-and-future-model-support)  
15. [**Frequently Asked Questions**](#frequently-asked-questions)  
16. [**Known Issues**](#known-issues)  
17. [**Download Options**](#download-options)  
18. [**Contributing**](#contributing)  
19. [**License**](#license)  
20. [**Acknowledgments**](#acknowledgments)  
21. [**Important Links**](#important-links)  
22. [**Author & Contact**](#author--contact)  

[↑ Back to top](#top)

---

<a id="project-status"></a>
## 📌 **2. Project Status**

| Item | Current implementation |
|---|---|
| Installer version | 2026.12.0001 (first release) |
| Operating system | Windows 10/11 x64 |
| Installer & SFX package | SFX EXE in GitHub Releases; `src/strata-avx-installer.ps1`, Windows PowerShell 5.1+ |
| Inference engine | Strata, built from source (latest release tag by default) |
| Engine geometry | `q4_lite` |
| CPU instruction floor | `STRATA_ISA_FLOOR=avx` |
| GPU backend | NVIDIA CUDA |
| Minimum GPU architecture | Compute capability 7.5 (`sm_75`, RTX 20-series) |
| Models | Qwen4-35B-A3B GGUF variants from the model database, or a custom Hugging Face URL |
| Default install root | `C:\AI` |
| Default context | 131,072 tokens (up to 1,048,576) |
| Default API port | 8080 |

Latest maintainer setup: Strata **v0.2.33** (head-to-head benchmark platform, 2026-12-17), CUDA Toolkit **13.5**. Newer Strata releases are picked up automatically and are not validated in advance.

[↑ Back to top](#top)

---

<a id="release-highlights"></a>
### 2.1 Release Highlights

**v2026.12.0001** → [Release Notes](https://github.com/FirstEverTech/Strata-AVX-Installer/releases/tag/v2026.12.0001)

### 🆕 **First Release**
- **Strata AVX Installer** — automated Windows setup of the [Strata](https://github.com/Niko1221/Strata) inference engine for CPUs with AVX but without AVX2. Builds the `q4_lite` engine with `STRATA_ISA_FLOOR=avx` and NVIDIA CUDA, downloads and prepares Qwen4-35B-A3B GGUF models, writes run configurations, creates desktop shortcuts and adds a notification-area (tray) menu.

### ✨ **Features**
- **Model database loaded from `data/gguf-llms-latest.md`** — models can be added without a new installer release; a built-in two-model list is the offline fallback.
- **Universal Intel style screens** — 7-screen installer flow with `[PASS]` / `[WARN]` / `[FAIL]` / `[ .. ]` status lines, self-hash verification and credits screen.
- **Launcher rewritten as `launch.ps1`** — colour-coded loading progress and a readiness box with the Chat and API endpoints.
- **Tray menu** — start/stop a model (a running one is closed first), live status (`[MODEL]`, `[CHAT]`, `[API]`, `[CONTEXT]`, `[IMAGES]`, `[WEB]`, `[FILES]`), benchmark, Startup with Windows. Skip it with `-NoTray`.
- **Context window** — own screen (7 screens in total); choices from 64K to 1M or a custom value; applies to all installed models and can be changed later in the tray menu `[CONTEXT]` (a running model is closed and reloaded).
- **Benchmark** — `Run LLM Benchmark` in the tray menu runs `strata_benchmark.py`; the script is downloaded from `data/strata_benchmark.py` (the built-in copy is the offline fallback).
- **Update** — `Update Strata AVX` (or `-Update`) reinstalls into the same folder with the installed models and the newest Strata release, without prompts; at the end it asks whether to delete the previous build folder(s).

### 🩹 **Bugfix**
- **Fixed: duplicate `-Debug` switch** — `-Debug` is handled via the common parameter (`DebugPreference`), fixing the "parameter defined multiple times" error.
- **Fixed: existing model files that differ from the current Hugging Face file** — kept with a warning instead of aborting (Strata pins an older revision).
- **Fixed: models whose list entry has no picture file** — get the default `mmproj-BF16.gguf`.
- **Fixed: a file already on disk with the same SHA-256 under another name** — linked instead of downloaded again (shard 2 of another quant).
- **Fixed: missing Hugging Face icon** — the file in the repository is `hugging-face.ico`.
- **Fixed: clipped buttons of the "Remove installed models" window.**
- **Fixed: `stars-graph.py` date-axis tick bug** — `FixedLocator` is in `matplotlib.ticker`, not `matplotlib.dates`; the branch runs only when the first star is less than 32 days old.

[↑ Back to top](#top)

---

<a id="key-features"></a>
## ✨ **3. Key Features**

<a id="automated-build-environment"></a>
### 🧰 3.1 Automated Build Environment

- Detects required tools and installs missing ones through `winget`.
- Git, Python 3.12, Visual Studio 2022 Build Tools (CMake, Ninja) and CUDA Toolkit.
- Node.js LTS and `uv` for the Files and Web tools (skipped with `-NoWebFiles`).

<a id="avx-only-engine-build"></a>
### ⚙️ 3.2 AVX-Only Engine Build

- Clones the selected Strata release.
- Compiles the `q4_lite` engine with CUDA, native experts and `STRATA_ISA_FLOOR=avx` for the detected GPU architecture.
- Reuses a matching build (same Strata tag, CUDA and GPU architecture) unless `-Rebuild` is given.

<a id="model-download-and-preparation"></a>
### 📦 3.3 Model Download and Preparation

- Model list downloaded from the repository; a built-in two-model list is the fallback.
- Resumable downloads with size and SHA-256 verification against Hugging Face metadata.
- Identical files are stored once under `_shared` and hard-linked into model folders.
- Prepares the 40-block trunk view, expert pack, tokenizer, expert profile and run configuration.
- `[S]` prepares Strata AVX (engine, tools, tray) without models; add models later by running the installer again or via `Configure Strata AVX`.

<a id="dedicated-launcher"></a>
### 🖥️ 3.4 Launcher and Shortcuts

- `launch.ps1` shows colour-coded loading progress and a readiness box with the endpoints.
- One desktop shortcut per model, with a vendor icon (Hugging Face icon as fallback).
- `Strata AVX Tray` shortcut on the desktop and in the Start menu.
- Closing the window or `Ctrl+C` stops the server.

<a id="tray-menu"></a>
### 🔔 3.5 Tray Menu

| Item | Function |
|---|---|
| `Version` / `Built on Strata vX - Engine Y` | Installer version; Strata release and engine version (click opens the release) |
| Model entries | Start a model (a running one is closed first). `[1]`, `[2]`… = number in the database; `[A]`, `[B]`… = models outside the list |
| `Trending LLMs on Hugging Face` | Opens the trending GGUF list (most of these models do not work with this engine) |
| `[MODEL]` `[CHAT]` `[API]` `[CONTEXT]` `[IMAGES]` `[WEB]` `[FILES]` | Live status; `[CONTEXT]` opens the context chooser |
| `Stop running LLM model` | Stops the server |
| `Run LLM Benchmark` | Benchmarks the running model |
| `Remove installed models...` | Deletes model, pack, config, log and shortcut |
| `Configure Strata AVX` | Runs the installer again |
| `Update Strata AVX` | See [3.8](#update) |
| `Startup with Windows (ON/OFF)` | Enabled on first installation |
| `Exit` | Closes the tray menu |

Skip the tray with `-NoTray`. It can be started again from the Start menu (`Strata AVX Tray`) or from the desktop shortcut.

<a id="context-window"></a>
### 🧠 3.6 Context Window

The installer asks for the context size (Enter = current value, 128K on a new installation; not asked when `[S]` skips the models). The same value applies to **all installed models** and can be changed later through `[CONTEXT]` in the tray menu; a running model is closed and reloaded.

Choices: 64K, 128K, 192K, 256K, 384K, 512K, 640K, 768K, 896K, 1M, or a custom value from 8192 to 1048576.

| System RAM | Recommended context (estimates) |
|---|---|
| 16 GB | 64K |
| 24 GB | 128K |
| 32 GB | 256K–512K |
| 48 GB | 512K–768K |
| 64 GB or more | up to 1M |

Maintainer observation: 32 GB system, CUDA 13.5, Cyber model at 256K — 23.7 of 31.9 GB RAM in use. Too large a context makes Windows swap to disk and the model becomes much slower.

Measured speed for every context size on a 32 GB system: [11.2](#context-vs-speed). Up to 512K the decode speed stays within 82–95% of the 64K value; above 512K it drops sharply.

<a id="benchmark"></a>
### ⏱️ 3.7 Benchmark

`Run LLM Benchmark` in the tray menu runs `strata_benchmark.py` (1.2.1) against the running model. From a terminal:

    <build folder>\terminal\.venv\Scripts\python.exe C:\AI\Strata-data\files\strata_benchmark.py --mode full

- `quick` (default): 1k and 8k prompts; `full`: 1k, 8k and 32k.
- Output in `benchmark-results\<stamp>\`: `report.md` (includes the configured context window), `results.json`, `samples.csv`, `submission.json`; one line is appended to `history.csv`.
- Before the test starts, the script asks whether to publish the result and for a nick (Enter = `Anonymous`). No GitHub account is needed. Published results: [Strata AVX Benchmark Results](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1).
- `--nick <name>`, `--publish` and `--no-publish` skip the questions.

<a id="update"></a>
### 🔄 3.8 Update

`Update Strata AVX` (or `-Update`) reinstalls the installed models with the newest Strata release without installer questions (the Windows UAC prompt remains):

- model files are kept, nothing is downloaded for them;
- port and context come from the existing run configurations;
- at the end it asks whether to delete the previous build folders (their processes are stopped and shortcuts removed).

<a id="resumable-setup"></a>
### 🔁 3.9 Resumable Setup

- Completed build and preparation steps are reused.
- Partial downloads resume.
- Run the installer again after a failure; logs are in `<build folder>\install-logs`.

[↑ Back to top](#top)

---

<a id="application-overview"></a>
## 🖼️ **4. Application Overview**

<!-- TODO: Replace with real screenshots once captured -->
| Phase 1 | Phase 2 | Phase 3 | Phase 4 |
|:---------------:|:--------------:|:-------------------:|:-------------------:|
| ![Security Check](assets/1.png) | ![Hardware Check](assets/2.png) | ![Model Selection](assets/3.png) | ![Context Window](assets/4.png) |
| *Security check and update check* | *Hardware pre-check and install folder* | *Model selection and disk space check* | *Context window and start confirmation* |

| Phase 5 | Phase 6 | Phase 7 | Phase 8 |
|:---------------:|:--------------:|:-------------------:|:-------------------:|
| ![Tools](assets/5.png) | ![Engine Build](assets/6.png) | ![Model Download](assets/7.png) | ![Tray Menu](assets/8.png) |
| *Git, Python, Build Tools, CUDA Toolkit* | *Strata sources, `q4_lite` engine, Python environment* | *Model download and preparation* | *Launcher, shortcuts, tray menu* |

The script requests Administrator rights and elevates itself. No Windows service is installed.

[↑ Back to top](#top)

---

<a id="system-requirements"></a>
## 📋 **5. System Requirements**

<a id="hardware-and-software"></a>
### 5.1 Hardware and Software

| Component | Requirement | Notes |
|---|---|---|
| Windows | 10/11, x64 | |
| CPU | AVX | AVX2 not required |
| GPU | NVIDIA, `sm_75`+ | RTX 20-series or newer |
| NVIDIA driver | Working `nvidia-smi` | Must support the installed CUDA Toolkit |
| VRAM | Warning below 11 GB | Less VRAM keeps more experts in RAM |
| RAM | Warning below 24 GB; 32 GB+ recommended | About 20 GB of experts are held in RAM |
| Disk | About 18 GB + model download sizes | ≈50 GB for one 32 GB model; about 5 GB for `-Update`. Checked right after model selection; if it does not fit, the choice is asked again |
| Internet | Required | GitHub, Hugging Face, package feeds, NVIDIA |
| Package manager | `winget` | Required for automatic dependency installation |
| Python | 3.12 by default | `-PythonVersion` |
| Build tools | VS 2022 Build Tools (C++, CMake, Ninja) | Installed or modified automatically |
| CUDA Toolkit | Newest installed by default | Or `-CudaVersion` |

`-Force` bypasses the hardware and disk gates; it cannot make an unsupported GPU or a CPU without AVX work.

<a id="gpu-backend-support-nvidia-only"></a>
### 5.2 GPU Backend Support (NVIDIA Only)

The installer is **NVIDIA CUDA only**: it detects the GPU through `nvidia-smi` and builds with `-DSTRATA_ENABLE_CUDA=ON`. With several GPUs, GPU 0 is used.

AMD GPUs are not configured. Strata upstream ships AMD HIP packages for **RDNA2 (RX 6000) and newer**. Older AMD cards (RX 580 / Polaris, gfx803) are not supported by Strata on Windows; use **llama.cpp with Vulkan** instead.

<a id="avx-and-avx2"></a>
### 5.3 AVX and AVX2

- The CPU must expose AVX.
- If AVX2 is present, the installer warns that the official Strata app can run the model directly; it still builds the AVX engine.
- On AVX-only CPUs the CPU share of the experts runs slower than on AVX2 CPUs.

<a id="memory-and-storage-notes"></a>
### 5.4 Memory and Storage Notes

Use a local NTFS drive, preferably an NVMe SSD: models are shared through hard links. Do not move the installation folder afterwards. Each model is roughly 22–57 GB to download.

[↑ Back to top](#top)

---

<a id="quick-start"></a>
## ⚡ **6. Quick Start**

<a id="method-1-sfx-executable-recommended"></a>
### 6.1 Method 1: SFX Executable (Recommended)

Download the SFX installer `.exe` (and matching `.sha256` file) from the [latest release](https://github.com/FirstEverTech/Strata-AVX-Installer/releases), then run it as Administrator:

```batch
# Run the released SFX executable as Administrator:
Strata-AVX-Installer-<version>.exe
```

<a id="method-2-powershell-direct"></a>
### 6.2 Method 2: PowerShell Direct

```powershell
# Run PowerShell as Administrator from src/ (or downloaded script):
Set-ExecutionPolicy -Scope Process Bypass
.\src\strata-avx-installer.ps1
```

<a id="method-3-powershell-gallery"></a>
### 6.3 Method 3: PowerShell Gallery

Install directly from PowerShell Gallery (run PowerShell as Administrator):

```powershell
Install-Script -Name strata-avx-installer
```

Update an existing PowerShell Gallery installation:

```powershell
Update-Script -Name strata-avx-installer
```

Run the installed script:

```powershell
strata-avx-installer
```

<a id="model-selection-examples"></a>
### 6.4 Model Selection Examples

```powershell
# Several models by number
.\src\strata-avx-installer.ps1 -Model "1,5"

# Every model in the database, unattended
.\src\strata-avx-installer.ps1 -Model all -Auto

# Custom model from Hugging Face
.\src\strata-avx-installer.ps1 -Model [https://huggingface.co/banyohavlusu23/Qwen4-35B-A3B-Fable-5-Coding-Distilled-GGUF](https://huggingface.co/banyohavlusu23/Qwen4-35B-A3B-Fable-5-Coding-Distilled-GGUF)
```

[↑ Back to top](#top)

---

<a id="command-line-options"></a>
## 🧭 **7. Command-Line Options**

| Parameter | Default | Description |
|---|---:|---|
| `-Model` | Interactive | Number, ID, comma-separated list, `all`, or a Hugging Face URL |
| `-Root` | `C:\AI` | Root folder for the build and data |
| `-StrataVersion` | `latest` | `latest` or a version such as `0.2.31` |
| `-CudaVersion` | `latest` | Newest installed Toolkit, or a specific installed version |
| `-PythonVersion` | `3.12` | Python version to detect/install |
| `-Port` | `8080` | Local server port |
| `-Context` | `131072` | Context window; when given, set for all installed models |
| `-Jobs` | `0` | Build parallelism; `0` = automatic (2–12) |
| `-Rebuild` | Off | Recompile the engine |
| `-Update` | Off | Reinstall installed models with the newest Strata |
| `-NoShortcuts` | Off | No desktop shortcuts |
| `-NoTray` | Off | No tray menu |
| `-NoWebFiles` | Off | Do not set up the Files and Web tools |
| `-KeepOfficialLaunchers` | Off | Keep upstream `START-HERE.bat` and `UPDATE.bat` |
| `-Force` | Off | Continue after a failed hardware or disk check |
| `-Yes` | Off | No installer questions (model selection still needs `-Model`) |
| `-Auto` | Off | Unattended: model No. 1 unless `-Model` is given; continues despite low disk space |
| `-Quiet` | Off | Relaunch hidden with `-Auto` |
| `-SkipVerify` | Off | Skip the script self-hash verification (testing) |
| `-Debug` | Off | Diagnostic output |

> When the script has to elevate itself, only `-Model`, `-Root`, `-StrataVersion`, `-CudaVersion`, `-Context`, `-Auto`, `-Update`, `-SkipVerify` and `-Debug` are passed on. To use the other switches, start PowerShell as Administrator.

[↑ Back to top](#top)

---

<a id="how-it-works"></a>
## 🔬 **8. How It Works**

<a id="security-checks"></a>
### 8.1 Security Checks

The script compares its SHA-256 with `strata-avx-installer-<version>-ps1.sha256` from the matching GitHub release and **stops** if the hash differs or cannot be downloaded (`-SkipVerify` disables this). It then reads [`src/strata-avx-installer.ver`](src/strata-avx-installer.ver) and offers to download a newer installer.

<a id="hardware-pre-check"></a>
### 8.2 Hardware Pre-Check

GPU name, VRAM, compute capability and driver through `nvidia-smi`; CPU AVX/AVX2 flags; physical RAM; PCIe link (warning below x8); free disk space.

<a id="dependency-detection"></a>
### 8.3 Dependency Detection

Missing tools are installed with `winget`. Newly installed tools may not be visible in the current process; the script then asks you to run it again.

<a id="strata-source-and-engine"></a>
### 8.4 Strata Source and Engine

The requested release of `https://github.com/Niko1221/Strata.git` is cloned and configured with:

    -DSTRATA_ENABLE_CUDA=ON
    -DSTRATA_NATIVE_EXPERTS=ON
    -DSTRATA_Q6K_EXPERTS=ON
    -DSTRATA_BUILD_TESTS=OFF
    -DCMAKE_CUDA_ARCHITECTURES=<detected>
    -DSTRATA_GEOMETRY=q4_lite
    -DSTRATA_ISA_FLOOR=avx

<a id="python-environment-and-model-tools"></a>
### 8.5 Python Environment and Picture Reader

A virtual environment is created in `terminal\.venv` with Strata's requirements. `strata-vision.exe` is taken from an installed official Strata app, from an earlier build folder, or from the official engine package. Without it the models run without picture input.

<a id="model-acquisition-and-preparation"></a>
### 8.6 Model Acquisition and Preparation

File size and SHA-256 are read from Hugging Face, the files are downloaded, then `qwen4_split_gguf.py` builds the trunk view and `iq_pack.py` the expert pack and tokenizer. A model entry without a picture file gets the default `mmproj-BF16.gguf`.

<a id="runtime-configuration"></a>
### 8.7 Runtime Configuration

One `<model id>.json` per model: pack, GGUF files, expert profile, context, KV (`int8`, `--kv-resident 16384`), port, CUDA library folders, engine path, optional vision, Files and Web tools. KV data beyond the resident part is streamed through system RAM.

<a id="launch"></a>
### 8.8 Launch

The shortcut runs `launch.ps1`, which starts Strata's Python server, opens the browser interface and shows the Chat and API endpoints once the server is ready.

[↑ Back to top](#top)

---

<a id="installation-layout"></a>
## 📁 **9. Installation Layout**

With the default `-Root C:\AI`:

    C:\AI\
    ├── Strata-<version>-avx-cuda-<cuda>\
    │   ├── Strata source checkout
    │   ├── build-q4lite\
    │   ├── terminal\.venv\
    │   ├── vision-reader\
    │   ├── <model id>.json
    │   ├── launch.ps1
    │   └── install-logs\
    │
    └── Strata-data\
        ├── models\
        │   ├── _shared\
        │   └── <model id>\
        ├── packs\
        │   └── <model id>\
        ├── files\          (Files tool folder, benchmark)
        ├── tray\
        └── icons\

Installer log: `%ProgramData%\strata_avx_install.log`.

[↑ Back to top](#top)

---

<a id="release-structure"></a>
## 📦 **10. Release Structure**

<a id="release-assets"></a>
### 10.1 Release Assets

Each GitHub Release publishes:
- **SFX EXE installer** (`.exe`) — self-extracting installer package
- **SHA-256 checksum file** (`.sha256`) — for verifying the release asset integrity

<a id="repository-layout"></a>
### 10.2 Repository Layout

Key files and folders in the repository:
- `src/strata-avx-installer.ps1` — main PowerShell installer script
- `src/strata-avx-installer.ver` — version metadata
- `data/gguf-llms-latest.md` — model database
- `data/strata_benchmark.py` — benchmark script
- `docs/` — technical guides and comparison articles (`STRATA-AVX-VS-MAGNITUDE_EN_2026.md`, `STRATA-AVX-VS-MAGNITUDE_PL_2026.md`)
- `assets/` — screenshots, graphs and visual assets
- `LICENSE.txt`, `CONTRIBUTING.md`, `KNOWN_ISSUES.md`

[↑ Back to top](#top)

---

<a id="performance"></a>
## 📊 **11. Performance**

Performance depends on the model, prompt length, context, GPU offload, VRAM capacity, system RAM bandwidth, PCIe link and engine version. Do not compare prefill and decode figures as if they measured the same operation.

<a id="maintainer-reported-result"></a>
### 11.1 Maintainer-Reported Result

The maintainer reports the following range for the Qwen4-35B-A3B setup:

| Stage | Reported throughput | Average speed |
|:---:|:---:|:---:|
| Prompt processing / prefill | 400-3,800 tokens/s | 1,000-1,800 tokens/s |
| Response generation / decode | 80-130 tokens/s | 110-125 tokens/s |

Reported test system:

- Motherboard: ASUS P9X79 Pro (Intel X79, PCIe 3.0, ReBAR 16GB Mod, NVMe Mod)
- CPU: Intel Xeon E5-1680 v2, overclocked to 4,375 MHz
- RAM: Corsair Vengeance 32GB DDR3-2400 @ 2333 MHz CL10-11-11-28 CR2 Quad-Channel Kit
- GPU: ASUS TUF Gaming GeForce RTX 4070 Ti 12GB GDDR6X OC, overclocked (+160/+1850 MHz)
- SSD: Samsung 990 PRO 4TB NVMe (Gen4 drive running at PCIe 3.0 x4 on X79)

These are maintainer-reported results, not independently reproduced benchmark figures. Results vary with prompt size, runtime state and configuration.

<a id="context-vs-speed"></a>
### 11.2 Context Size vs Speed

Benchmark `strata_benchmark.py` 1.0.3, mode `quick` (1k and 8k prompts, 4 runs each), 2026-12-15. Model `qwen4-35b-a3b-gguf` (UD-IQ4_XS), Strata 0.2.31, engine 0.1.80, installer 2026.12.0001. The context window was changed in the tray menu between runs. Test system: Intel Xeon E5-1680 v2 (AVX), 32 GB RAM, RTX 4070 Ti 12 GB (driver 621.47), Windows 11. Values below are for the 8k prompt.

<img width="2000" height="1080" alt="Performance_Graph" src="https://github.com/user-attachments/assets/29a3baf8-b630-4e50-8cce-e778f297628c" />

&nbsp;

| Context window | Decode t/s | Decode vs 64K | Prefill t/s | Prefill vs 64K |
|---:|---:|---:|---:|---:|
| 64K | 124.8 | 100% | 3,633 | 100% |
| 128K | 118.2 | 95% | 3,820 | 105% |
| 192K | 115.8 | 93% | 3,689 | 102% |
| 256K | 110.7 | 89% | 3,069 | 84% |
| 384K | 102.2 | 82% | 2,337 | 64% |
| 512K | 106.7 | 85% | 1,846 | 51% |
| 640K | 77.8 | 62% | 1,506 | 41% |
| 768K | 67.2 | 54% | 1,415 | 39% |
| 896K | 49.3 | 40% | 1,110 | 31% |
| 1M | 38.8 | 31% | 983 | 27% |

- Up to 192K the context size costs at most 7% of the decode speed.
- Decode stays roughly flat from 256K to 512K; the difference between 384K and 512K is within the run-to-run spread.
- Above 512K decode drops sharply (−27% from 512K to 640K), and prefill falls gradually from 256K.
- RAM usage was not recorded during these runs, so the cause of the drop above 512K is not established; swapping on a 32 GB system is a likely candidate.
- One system, one model, 4 runs per size: treat the numbers as indicative.

[↑ Back to top](#top)

---

<a id="model-variants-explained"></a>
## 🧬 **12. Models**

<a id="model-database"></a>
### 12.1 Model Database

State of [`data/gguf-llms-latest.md`](data/gguf-llms-latest.md); maintainer installation test on 2026-12-15:

| No. | Model | Quantization | Download | Maintainer test |
|:---:|---|---|---:|---|
| 1 | [Qwen4 35B A3B](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF) | UD-IQ4_XS | 32.0 GB | ✅ Installs |
| 2 | [Qwen4 35B A3B Abliterated](https://huggingface.co/SC117/Qwen4-35B-A3B-abliterated-UD-GGUF) | UD-IQ4_XS | 32.0 GB | ✅ Installs |
| 3 | [Qwen4 35B A3B GSQ-RCO](https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF) | IQ3_XXS + Q8_0 n-gram | 37.3 GB | ✅ Installs |
| 4 | [Qwen4 35B A3B Uncensored](https://huggingface.co/AtomicChat/Qwen4-35B-A3B-Uncensored-GGUF) | AD-IQ4_XS | 35.4 GB | ✅ Installs |
| 5 | [Qwen4 35B A3B Cyber](https://huggingface.co/sergiogmn/Qwen4-35B-A3B-Cyber-GGUF) | Q4_K_M | 32.9 GB | ✅ Installs |
| 6 | [Qwen4 35B A3B Abliterated Mix](https://huggingface.co/orcarouter/Qwen4-35B-A3B-abliterated-GGUF) | Mix-31G | 30.9 GB | ✅ Installs |
| 7 | [Qwen4 35B A3B Fable-5 Coding Distilled](https://huggingface.co/banyohavlusu23/Qwen4-35B-A3B-Fable-5-Coding-Distilled-GGUF) | Q4_K_M | 22.0 GB | ✅ Installs |
| 8 | [Swift Qwen4 35B A3B GSQ-RCO](https://huggingface.co/ukisai/Swift-Qwen4-35B-A3B-GSQ-RCO-GGUF) | IQ3_XXS + BF16 n-gram | 56.5 GB | ✅ Installs |

All 8 database models install. A failing model aborts the run, including `-Model all`.

<a id="reading-the-file-names"></a>
### 12.2 Reading the File Names

| Part of the name | Meaning |
|---|---|
| `BF16` | 16-bit weights |
| `Q8_0` … `Q4_K_M` | Quantization bit depth and variant; fewer bits = smaller file, lower fidelity |
| `IQ4_XS`, `IQ3_XXS`, `IQ2_S` | llama.cpp "I-quants" |
| `UD-` | Unsloth Dynamic: per-layer mix of precisions |
| `AD-`, `Mix-31G`, `GSQ-RCO` | Publisher-specific quantization mixes; see the model card |
| `n-gram` / PLE | Separate embedding table file or shard |
| `mmproj` | Picture projector |

<a id="avx1-kernels"></a>
### 12.3 AVX1 Kernels

Strata v0.2.31+ has dedicated AVX1 kernels (`iq_avx1.cpp`) for `IQ4_XS` (gate/up), `IQ4_NL`, `IQ3_XXS`, `IQ3_S`, `IQ2_S` and `Q2_0` (down). Other formats, including `Q4_K_M`, run on ggml-cpu kernels.

The installer does not download MTP files and writes `drafting: off` in the run configuration.

<a id="custom-models"></a>
### 12.4 Custom Models and Manual Download

**Custom model:** `-Model` accepts `https://huggingface.co/<repo>` (all `.gguf` files in the repository root except `mmproj`) or a single `.gguf` file URL. Folder URLs are not supported, so split models in subfolders cannot be installed this way. The model must be Qwen4-35B-A3B.

**Manual download:** place the files, with their original names, in `<root>\Strata-data\models\_shared\` before running the installer. They are verified and linked instead of downloaded.

[↑ Back to top](#top)

---

<a id="security-and-verification"></a>
## 🔐 **13. Security and Verification**

- Script self-hash verification against the release asset (see [8.1](#security-checks)).
- HTTPS for GitHub and Hugging Face.
- Downloaded model files are checked for size and SHA-256. A fresh download with a wrong hash is deleted. A file **already on disk** with the correct size but a different hash is kept with a warning (upstream files can be re-uploaded).
- Logs in `install-logs` and `%ProgramData%\strata_avx_install.log`.
- No API keys required.

**Scope note:** this is not a formal security audit. The installer runs elevated and invokes third-party package managers, build tools, upstream source code and model repositories. The script also downloads the model list, credits text, benchmark script and icons from this repository; the self-hash does not cover them. Review the source before running it.

[↑ Back to top](#top)

---

<a id="current-scope-and-future-model-support"></a>
## 🧩 **14. Current Scope**

The engine is compiled for the `q4_lite` geometry and the preparation steps are Qwen4-specific. A new Qwen4-35B-A3B quantization can be added to the model database; another model family needs a different engine shape and preparation workflow. "All GGUF models supported" is not true.

[↑ Back to top](#top)

---

<a id="frequently-asked-questions"></a>
## ❓ **15. Frequently Asked Questions**

### Does this require AVX2?

No. The engine is built with `STRATA_ISA_FLOOR=avx`. The CPU must support AVX.

### Does this run on an Intel Xeon E5 v2?

Yes, that is the maintainer's test platform (see [Performance](#performance)).

### Can I use an AMD CPU?

The script checks instruction flags, not the CPU vendor. Report the exact CPU model with compatibility feedback.

### Can I use an AMD or Intel GPU, or a GPU older than RTX 20-series?

No. NVIDIA `sm_75` or newer is required. `-Force` does not add hardware support.

### Does the installer support models other than Qwen4-35B-A3B?

No.

### Can several models be installed?

Yes. Only one runs at a time on the configured port.

### Where are the logs?

`<build folder>\install-logs\` and `%ProgramData%\strata_avx_install.log`.

### What if installation fails?

Read the last log, fix the reported issue and run the installer again.

### Is image input always available?

No. It needs `strata-vision.exe` and a projector file.

[↑ Back to top](#top)

---

<a id="known-issues"></a>
## 🐛 **16. Known Issues**

See [KNOWN_ISSUES.md](KNOWN_ISSUES.md). Current constraints:

- Only Qwen4-35B-A3B GGUF files work, and `gate` and `up` expert tensors must use the same quantization type.
- NVIDIA CUDA only.
- Some switches are lost when the script elevates itself (see [7](#command-line-options)).
- Hugging Face folder URLs are rejected.
- Vision is optional and depends on obtaining `strata-vision.exe`.
- Newly installed dependencies may require running the script again.

[↑ Back to top](#top)

---

<a id="download-options"></a>
## 📥 **17. Download Options**

### 1. SFX Executable & SHA-256 (Recommended)

Download the SFX installer `.exe` and matching `.sha256` file from [Releases](https://github.com/FirstEverTech/Strata-AVX-Installer/releases).

### 2. PowerShell Gallery

Install-Script -Name strata-avx-installer
strata-avx-installer

### 3. Source Code (`src/`)

git clone https://github.com/FirstEverTech/Strata-AVX-Installer.git
cd Strata-AVX-Installer
.\src\strata-avx-installer.ps1

A modified copy that differs from the released file fails the self-hash check; use `-SkipVerify` for testing/development. No prebuilt engine binary is included; Strata is built on the target PC.

[↑ Back to top](#top)

---

<a id="contributing"></a>
## 🤝 **18. Contributing**

Contributions are welcome, especially:

- Testing on AVX-only Intel and AMD CPUs.
- Testing different NVIDIA GPU generations and CUDA Toolkit versions.
- Improving dependency detection and recovery.
- Adding validated model-family integrations.
- Improving logs, diagnostics and documentation.

Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request. Do not submit model compatibility claims without a reproducible configuration and test details.

[↑ Back to top](#top)

---

<a id="license"></a>
## 📄 **19. License**

The installer repository is licensed under the MIT License; see [LICENSE.txt](LICENSE.txt). Strata and other third-party components remain subject to their own licenses. Model weights are distributed by their respective publishers under their own terms; this repository does not relicense them.

[↑ Back to top](#top)

---

<a id="acknowledgments"></a>
## 🙏 **20. Acknowledgments**

- [Niko1221 / Strata](https://github.com/Niko1221/Strata) — inference engine.
- GGUF publishers: [unsloth](https://huggingface.co/unsloth), [SC117](https://huggingface.co/SC117), [ISTA-DASLab](https://huggingface.co/ISTA-DASLab), [AtomicChat](https://huggingface.co/AtomicChat), [sergiogmn](https://huggingface.co/sergiogmn), [orcarouter](https://huggingface.co/orcarouter), [banyohavlusu23](https://huggingface.co/banyohavlusu23), [ukisai](https://huggingface.co/ukisai).
- [Hugging Face](https://huggingface.co/) — model hosting and file metadata.
- Microsoft, NVIDIA, Python and the open-source build-tool maintainers.

[↑ Back to top](#top)

---

<a id="important-links"></a>
## 🔗 **21. Important Links**

- [Repository](https://github.com/FirstEverTech/Strata-AVX-Installer)
- [Releases](https://github.com/FirstEverTech/Strata-AVX-Installer/releases)
- [Issues](https://github.com/FirstEverTech/Strata-AVX-Installer/issues)
- [Discussions](https://github.com/FirstEverTech/Strata-AVX-Installer/discussions)
- [Strata upstream](https://github.com/Niko1221/Strata)
- [Strata releases](https://github.com/Niko1221/Strata/releases)
- [Model database](data/gguf-llms-latest.md)
- [Strata AVX vs Magnitude (EN)](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md)
- [Strata AVX vs Magnitude (PL)](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md)

[↑ Back to top](#top)

---

<a id="author--contact"></a>
## 🧑‍💻 **22. Author & Contact**

<img width="600" alt="Author Photo" title="Marcin Grygiel aka FirstEver and AI" src="https://github.com/user-attachments/assets/452c8553-5059-47c6-9ff9-d73443bb6c06" />  

### **Marcin Grygiel** aka FirstEver

- 🌐 **Website**: [www.firstever.tech](https://www.firstever.tech)
- 💼 **LinkedIn**: [Marcin Grygiel](https://www.linkedin.com/in/marcin-grygiel/)
- 🔧 **GitHub**: [FirstEverTech](https://github.com/FirstEverTech)
- 📧 **Contact**: [Contact Form](https://www.firstever.tech/contact)  

---

> **⚠️ Disclaimer**  
> All tools and projects provided by FirstEver Technology are shared **"as-is"** for educational, research, and convenience purposes only.  
> 
> While I strive for accuracy, security, and reliability, **you assume full responsibility** for verifying compatibility and functionality in your specific environment. Always cross-check critical updates, patches, or system modifications through **official vendor channels** before deployment in production.  
> 
> I believe in full transparency—source code, methodologies, and supporting databases (where applicable) are open for community review, auditing, and contributions.

[↑ Back to top](#top)
