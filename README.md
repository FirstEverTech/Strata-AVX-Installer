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

[![Windows](https://img.shields.io/badge/Windows-10%2F11-blue?style=flat-square)](https://www.microsoft.com/windows)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blueviolet?style=flat-square)](https://learn.microsoft.com/powershell/)
[![CPU](https://img.shields.io/badge/CPU-AVX%20required-orange?style=flat-square)](#system-requirements)
[![GPU](https://img.shields.io/badge/GPU-NVIDIA%20CUDA-76B900?style=flat-square&logo=nvidia)](https://developer.nvidia.com/cuda-toolkit)
[![Models](https://img.shields.io/badge/Models-GGUF-informational?style=flat-square)](https://huggingface.co/)
[![License](https://img.shields.io/badge/License-MIT-0056b3?style=flat-square)](LICENSE.txt)
[![Issues](https://img.shields.io/github/issues/FirstEverTech/Strata-AVX-Installer?style=flat-square&label=Issues)](https://github.com/FirstEverTech/Strata-AVX-Installer/issues)

## 🔧 Run Local AI on AVX CPUs — No AVX2 Required

**Strata AVX Installer** automates the Windows setup of the [Strata inference engine](https://github.com/Niko1221/Strata), compiling its `q4_lite` engine with `STRATA_ISA_FLOOR=avx` and NVIDIA CUDA support. It then downloads and prepares the supported GGUF model files, creates run configurations, and generates desktop launchers.

The key goal is to make local inference practical on systems whose CPUs support **AVX but do not support AVX2** — without requiring users to manually assemble the build environment.

The installer currently configures **Qwen4-35B-A3B (UD-IQ4_XS)** and its abliterated variant. The repository name is intentionally engine-focused: support for additional model families can be added without renaming the project. Other models are **not yet selectable in the current installer**.

This project was built through a pragmatic collaboration between human expertise and AI-assisted tooling.

### Why This Tool Exists

Many current inference binaries target newer CPU instruction sets. Older but still capable workstations and enthusiast systems may have AVX, substantial system memory and a modern NVIDIA GPU, but lack AVX2.

This installer builds Strata locally with an AVX instruction-set floor and enables CUDA acceleration for supported NVIDIA GPUs. Model preparation and runtime configuration are automated as part of the same workflow.

This installer targets NVIDIA GPUs only. AVX compatibility is a CPU-side concern and does not imply support for non-NVIDIA GPUs.

> **Important:** AVX compatibility does not mean that every CPU-only operation is accelerated. CPU-side work, memory bandwidth, PCIe transfer speed, available RAM and GPU VRAM all affect the final performance.

---

<a id="table_of_contents"></a>
## 📑 **1. Table of Contents**

1. [**Table of Contents**](#table_of_contents)  
2. [**Project Status**](#project-status)  
3. [**Key Features**](#key-features)  
   3.1 [Automated Build Environment](#automated-build-environment)  
   3.2 [AVX-Only Engine Build](#avx-only-engine-build)  
   3.3 [Model Download and Preparation](#model-download-and-preparation)  
   3.4 [Dedicated Launcher](#dedicated-launcher)  
   3.5 [Resumable Setup](#resumable-setup)  
4. [**Application Overview**](#application-overview)  
5. [**System Requirements**](#system-requirements)  
   5.1 [Hardware and Software](#hardware-and-software)  
   5.2 [GPU Backend Support (NVIDIA Only)](#gpu-backend-support-nvidia-only)  
   5.3 [AVX and AVX2](#avx-and-avx2)  
   5.4 [Memory and Storage Notes](#memory-and-storage-notes)  
6. [**Quick Start**](#quick-start)  
7. [**Command-Line Options**](#command-line-options)  
8. [**How It Works**](#how-it-works)  
   8.1 [Hardware Pre-Check](#hardware-pre-check)  
   8.2 [Dependency Detection](#dependency-detection)  
   8.3 [Strata Source and Engine](#strata-source-and-engine)  
   8.4 [Python Environment and Model Tools](#python-environment-and-model-tools)  
   8.5 [Model Acquisition and Preparation](#model-acquisition-and-preparation)  
   8.6 [Runtime Configuration](#runtime-configuration)  
   8.7 [Launch](#launch)  
9. [**Installation Layout**](#installation-layout)  
10. [**Performance**](#performance)  
    10.1 [Maintainer-Reported Result](#maintainer-reported-result)  
11. [**Model Variants Explained**](#model-variants-explained)  
    11.1 [What Quantization Means](#what-quantization-means)  
    11.2 [Reading the File Names](#reading-the-file-names)  
    11.3 [What the Installer Uses](#what-the-installer-uses)  
    11.4 [Quality Loss at a Glance](#quality-loss-at-a-glance)  
    11.5 [MTP (Multi-Token Prediction)](#mtp-multi-token-prediction)  
12. [**Security and Verification**](#security-and-verification)  
13. [**Current Scope and Future Model Support**](#current-scope-and-future-model-support)  
14. [**Frequently Asked Questions**](#frequently-asked-questions)  
15. [**Known Issues**](#known-issues)  
16. [**Download Options**](#download-options)  
17. [**Contributing**](#contributing)  
18. [**License**](#license)  
19. [**Acknowledgments**](#acknowledgments)  
20. [**Important Links**](#important-links)  
21. [**Author & Contact**](#author--contact)  

[↑ Back to top](#top)

---

<a id="project-status"></a>
## 📌 **2. Project Status**

**Status:** Initial public documentation

| Item | Current implementation |
|---|---|
| Operating system | Windows 10/11 x64 |
| Installer | PowerShell 5.1+ |
| Inference engine | Strata, built from source |
| Engine geometry | `q4_lite` |
| CPU instruction floor | `STRATA_ISA_FLOOR=avx` |
| GPU backend | NVIDIA CUDA |
| Minimum GPU architecture | Compute capability 7.5 (`sm_75`, RTX 20-series or newer) |
| Current model choices | Qwen4-35B-A3B IQ4_XS; abliterated variant |
| Model format | GGUF |
| Default install root | `C:\AI` |
| Default context | 131,072 tokens |
| Default API port | 8080 |

The installer version embedded in the supplied script is **1.0**. Its tested design metadata identifies Strata **v0.2.28**, engine **0.1.75.0**, CUDA Toolkit **13.5**, dated **2026-12-06**. These are the versions recorded by the script, not a promise that newer upstream releases have been validated.

[↑ Back to top](#top)

---

<a id="key-features"></a>
## ✨ **3. Key Features**

<a id="automated-build-environment"></a>
### 🧰 3.1 Automated Build Environment

- Detects required tools and installs missing components through `winget` where available.
- Supports Git, Python, Visual Studio 2022 Build Tools, CMake, Ninja and CUDA Toolkit.
- Locates an installed CUDA Toolkit or installs the newest available package through `winget`.
- Uses the Visual Studio C++ toolchain to configure and compile Strata.

<a id="avx-only-engine-build"></a>
### ⚙️ 3.2 AVX-Only Engine Build

- Clones the Strata source repository.
- Configures the `q4_lite` engine.
- Enables CUDA and native expert support.
- Sets `STRATA_ISA_FLOOR=avx`, avoiding an AVX2 requirement in the engine build.
- Targets the detected NVIDIA GPU architecture.
- Reuses an existing matching build unless `-Rebuild` is specified.

<a id="model-download-and-preparation"></a>
### 📦 3.3 Model Download and Preparation

- Reads model file metadata from Hugging Face.
- Downloads model shards using resumable transfers.
- Verifies downloaded files against the file metadata SHA-256 values.
- Reuses shared model files through hard links where possible.
- Prepares the model trunk view and expert pack.
- Creates an expert profile and a Strata run configuration.
- Supports the standard and abliterated Qwen4 model variants.

<a id="dedicated-launcher"></a>
### 🖥️ 3.4 Dedicated Launcher

- Creates a PowerShell launcher with readable, colour-coded status output.
- Displays model loading progress and server readiness information.
- Opens the local interface unless `-NoOpen` is passed to the launcher.
- Creates one desktop `.bat` launcher per selected model.
- Uses the configured local server port.

<a id="resumable-setup"></a>
### 🔁 3.5 Resumable Setup

- Completed build and preparation steps are detected and reused where possible.
- Partial downloads can be resumed.
- Logs are written under the build folder in `install-logs`.
- The installer can be run again after a failure; inspect the log for the failed stage.

[↑ Back to top](#top)

---

<a id="application-overview"></a>
## 🖼️ **4. Application Overview**

The installer follows this sequence:

| Phase | Operation |
|---|---|
| 1 | Inspect Windows, CPU instruction flags, NVIDIA GPU, VRAM, RAM, PCIe link and disk space |
| 2 | Select the standard model, abliterated model or both |
| 3 | Detect/install build dependencies |
| 4 | Clone the selected Strata release |
| 5 | Configure and compile the AVX + CUDA engine |
| 6 | Prepare the Python environment and Strata requirements |
| 7 | Obtain the optional vision component when available |
| 8 | Download and prepare the selected model files |
| 9 | Write run configuration and desktop launchers |

The installer does not install a Windows service. The generated launcher starts the local Strata server in a console window; closing that window or pressing `Ctrl+C` stops the server.

[↑ Back to top](#top)

---

<a id="system-requirements"></a>
## 📋 **5. System Requirements**

<a id="hardware-and-software"></a>
### 5.1 Hardware and Software

| Component | Minimum / requirement | Notes |
|---|---|---|
| Windows | Windows 10/11, x64 | 64-bit operating system required |
| CPU | AVX | AVX2 is not required by this build configuration |
| GPU | NVIDIA, compute capability 7.5+ (`sm_75`) | RTX 20-series or newer architecture |
| NVIDIA driver | Working driver with `nvidia-smi` | Driver must support the installed CUDA Toolkit |
| VRAM | 11 GB recommended by installer checks | Lower VRAM may leave more experts in system RAM |
| RAM | 24 GB minimum warning threshold; 32 GB+ recommended | Model experts are held partly in system RAM |
| Disk | Approximately 59 GB per model selection, plus build/tool space | Installer estimates 59 GB for one model and adds 41 GB for each additional model |
| Internet | Required | GitHub, Hugging Face, package feeds and NVIDIA downloads |
| Package manager | `winget` recommended | Required for automatic dependency installation |
| Python | 3.12 by default | Installer uses the requested Python version |
| Build tools | Visual Studio 2022 Build Tools with C++ tools, CMake and Ninja | Installed or modified through `winget` / VS Installer |
| CUDA Toolkit | Latest detected by default | Or choose an installed version with `-CudaVersion` |

**GPU compatibility is checked using compute capability.** The script rejects architectures below `sm_75` unless `-Force` is used. `-Force` bypasses the installer's hardware/disk gate; it cannot make an unsupported GPU or missing CPU instruction set work.

<a id="gpu-backend-support-nvidia-only"></a>
### 5.2 GPU Backend Support (NVIDIA Only)

The current installer is **NVIDIA CUDA only**. It detects the GPU through `nvidia-smi`, requires compute capability 7.5 (`sm_75`) or newer, and builds Strata with `-DSTRATA_ENABLE_CUDA=ON`.

AMD GPUs are **not** configured by this installer. Strata upstream does ship AMD HIP packages, but they target **RDNA2 (RX 6000) and newer** — and the installer would need a separate detection path, HIP toolchain setup and model-independent build flags. That is out of scope for version 1.0.

**Older AMD cards (RX 580 / Polaris, gfx803) are not supported by Strata at all** on Windows. There is no official ROCm/HIP path for gfx803, and the community workaround requires Linux, patched ROCm and source modifications. For RX 580, use **llama.cpp with Vulkan** on the same GGUF files instead.

<a id="avx-and-avx2"></a>
### 5.3 AVX and AVX2

- The CPU must expose AVX.
- AVX2 is not required by the selected engine build configuration.
- If AVX2 is present, the installer still builds the AVX-floor engine.
- The installer warns that CPU-side expert work can be slower on AVX-only CPUs than on AVX2 systems.

<a id="memory-and-storage-notes"></a>
### 5.4 Memory and Storage Notes

The installer warns below 24 GB RAM and recommends 32 GB or more. It warns below 11 GB VRAM because more expert data may remain in system RAM. The actual memory requirement depends on model selection, runtime configuration, context length and the amount of data kept in RAM/VRAM.

The script's disk-space estimate is an installation gate, not a precise prediction of final disk usage. Keep additional free space for source checkout, compilation, Python packages, temporary downloads and logs.

[↑ Back to top](#top)

---

<a id="quick-start"></a>
## ⚡ **6. Quick Start**

### 1. Download the installer

Download `install-strata-qwen4-avx.ps1` from the repository or the latest GitHub Release (when published).

### 2. Run from PowerShell

Open PowerShell and run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\install-strata-qwen4-avx.ps1
```

The installer checks the PC, presents the model choices and asks for confirmation before starting.

### 3. Install both current model variants

```powershell
.\install-strata-qwen4-avx.ps1 -Model both
```

### 4. Run without interactive confirmation

```powershell
.\install-strata-qwen4-avx.ps1 -Model standard -Yes
```

`-Yes` skips the installer's start confirmation. It does not imply that Windows, `winget` or other installers will never display their own prompts.

[↑ Back to top](#top)

---

<a id="command-line-options"></a>
## 🧭 **7. Command-Line Options**

| Parameter | Default | Description |
|---|---:|---|
| `-Model` | Interactive | `standard`, `abliterated` or `both` |
| `-Root` | `C:\AI` | Root directory for the Strata build and shared data |
| `-StrataVersion` | `latest` | `latest` or a specific Strata release version |
| `-CudaVersion` | `latest` | Newest installed Toolkit, or a specific installed version |
| `-PythonVersion` | `3.12` | Python version to detect/install |
| `-Port` | `8080` | Local server port written into the run configuration and shortcut |
| `-Context` | `131072` | Maximum context value written into the model configuration |
| `-Jobs` | `0` | Build parallelism; `0` means automatic |
| `-Rebuild` | Off | Recompile even if a matching build already exists |
| `-NoShortcuts` | Off | Do not create desktop `.bat` shortcuts |
| `-KeepOfficialLaunchers` | Off | Do not rename upstream `START-HERE.bat` and `UPDATE.bat` |
| `-Force` | Off | Continue after a failed hardware or disk-space check |
| `-Yes` | Off | Skip the installer's start confirmation |

### Examples

```powershell
# Interactive model selection
.\install-strata-qwen4-avx.ps1

# Install the standard model
.\install-strata-qwen4-avx.ps1 -Model standard

# Install the abliterated variant
.\install-strata-qwen4-avx.ps1 -Model abliterated

# Install both variants
.\install-strata-qwen4-avx.ps1 -Model both

# Use a different data/build root and port
.\install-strata-qwen4-avx.ps1 -Root "D:\LocalAI" -Port 8081

# Use an explicitly installed CUDA Toolkit
.\install-strata-qwen4-avx.ps1 -CudaVersion 13.5

# Rebuild the engine
.\install-strata-qwen4-avx.ps1 -Rebuild

# Do not create desktop shortcuts
.\install-strata-qwen4-avx.ps1 -NoShortcuts

# Bypass hardware/disk checks (advanced; use only when you understand the consequences)
.\install-strata-qwen4-avx.ps1 -Force
```

[↑ Back to top](#top)

---

<a id="how-it-works"></a>
## 🔬 **8. How It Works**

<a id="hardware-pre-check"></a>
### 8.1 Hardware Pre-Check

The installer verifies a 64-bit Windows environment and queries NVIDIA through `nvidia-smi`. It reads GPU name, VRAM, compute capability and driver version; checks CPU AVX/AVX2 flags; reads physical RAM; and attempts to inspect the PCIe link.

<a id="dependency-detection"></a>
### 8.2 Dependency Detection

Missing tools are installed with `winget` when available. The installer checks Git, the requested Python version, Visual Studio 2022 Build Tools, CMake, Ninja and CUDA Toolkit. Some newly installed tools may not become visible in the current process environment immediately; the script can ask you to restart and run it again.

<a id="strata-source-and-engine"></a>
### 8.3 Strata Source and Engine

The installer clones `https://github.com/Niko1221/Strata.git`, selects the requested release and configures CMake with the following key options:

```text
-DSTRATA_ENABLE_CUDA=ON
-DSTRATA_NATIVE_EXPERTS=ON
-DSTRATA_Q6K_EXPERTS=ON
-DSTRATA_BUILD_TESTS=OFF
-DSTRATA_GEOMETRY=q4_lite
-DSTRATA_ISA_FLOOR=avx
```

The CUDA architecture is derived from the detected GPU. The resulting build is stored separately from model data.

<a id="python-environment-and-model-tools"></a>
### 8.4 Python Environment and Model Tools

The installer prepares the Strata terminal environment, creates/uses its virtual environment and installs the pinned Python requirements. It also attempts to obtain the Strata vision executable; if it cannot be obtained, the model can still be configured without picture input.

<a id="model-acquisition-and-preparation"></a>
### 8.5 Model Acquisition and Preparation

The current model definitions point to:

- Standard: `unsloth/Qwen4-35B-A3B-GGUF`
- Abliterated: `SC117/Qwen4-35B-A3B-abliterated-UD-GGUF`

The script reads the Hugging Face file listing and expected file hashes/sizes, downloads the required GGUF shards, prepares a 40-block trunk view, builds the expert pack and tokenizer, and writes an expert profile. Files shared between the two variants are stored once under `_shared` and linked into each model directory where possible.

<a id="runtime-configuration"></a>
### 8.6 Runtime Configuration

A JSON run configuration is generated for each selected model. It records the model pack, native GGUF files, expert profile/cache settings, context, KV settings, port, CUDA library directories and engine executable. If the vision executable is available, the configuration also includes the vision component and projection file.

<a id="launch"></a>
### 8.7 Launch

The generated desktop shortcut invokes `launch.ps1`. The launcher starts Strata's Python server with the selected configuration and displays the local Chat and API endpoints after the server reports readiness.

[↑ Back to top](#top)

---

<a id="installation-layout"></a>
## 📁 **9. Installation Layout**

With the default `-Root C:\AI`:

```text
C:\AI\
├── Strata-<version>-avx-cuda-<cuda>\
│   ├── Strata source checkout
│   ├── engine build
│   ├── terminal\
│   │   └── .venv\
│   ├── run configuration JSON files
│   ├── launch.ps1
│   └── install-logs\
│
└── Strata-data\
    ├── models\
    │   ├── _shared\
    │   ├── qwen4-35b-a3b\
    │   └── qwen4-35b-a3b-abliterated\
    ├── packs\
    │   ├── qwen4-35b-a3b-ud-iq4_xs\
    │   └── qwen4-35b-a3b-abliterated-ud-iq4_xs\
    └── files\
```

The actual build folder includes the resolved Strata and CUDA versions. The `files` directory is reserved for potential future use and is not currently used by the installer.

[↑ Back to top](#top)

---

<a id="performance"></a>
## 📊 **10. Performance**

Performance depends on the model, prompt length, context, GPU offload, VRAM capacity, system RAM bandwidth, PCIe link and engine version. Do not compare prefill and decode figures as if they measured the same operation.

<a id="maintainer-reported-result"></a>
### 10.1 Maintainer-Reported Result

The maintainer reports the following range for the current Qwen4 setup:

| Stage | Reported throughput | Average speed | Screenshot |
|:---:|:---:|:---:|:---:|
| Prompt processing / prefill | 400-3,100 tokens/s | 500-1,000 tokens/s | <img width="380" alt="image" src="https://github.com/user-attachments/assets/043af8ec-26be-44c9-aebf-8ae787719261" /> |
| Response generation / decode | 80-190 tokens/s | 110-130 tokens/s | <img width="380" alt="image" src="https://github.com/user-attachments/assets/575374d1-d72c-41b1-b442-43d7442bfa3b" /> |

Reported test system:

- Motherboard: ASUS P9X79 Pro (Intel X79, PCIe 3.0, ReBAR 16GB Mod, NVMe Mod)
- CPU: Intel Xeon E5-1680 v2, overclocked to 4,375 MHz
- RAM: Corsair Vengeance 32GB DDR3-2400 @ 2333 MHz CL10-12-12-31 Quad-Channel Kit
- GPU: ASUS TUF Gaming GeForce RTX 4070 Ti 12GB GDDR6X OC, overclocked (+160/+1850 MHz)
- SSD: Samsung 990 PRO 4TB NVMe (Gen4 drive running at PCIe 3.0 x4 on X79)

These are maintainer-reported results, not independently reproduced benchmark figures. Results vary with prompt size, runtime state and configuration.

[↑ Back to top](#top)

---

<a id="model-variants-explained"></a>
## 🧬 **11. Model Variants Explained**

The Hugging Face repositories for these models contain many files. They are **not different models** — they are the same model stored at different precision levels (quantizations), plus one optional add-on (MTP). Choosing a variant is a trade-off between **size, speed and quality**.

<a id="what-quantization-means"></a>
### 11.1 What Quantization Means

The original model is stored in **BF16** (16 bits per weight), about 70 GB for this 35B model. Quantization compresses the weights to fewer bits — 8, 6, 5, 4, 3 or even 2 — so the file becomes smaller and faster to run, at the cost of some accuracy. For a Mixture-of-Experts (MoE) model like Qwen4-35B-A3B, the quality loss is usually smaller than for a dense model of the same size, because only 3B parameters are active per token.

<a id="reading-the-file-names"></a>
### 11.2 Reading the File Names

| Part of the name | Meaning |
|---|---|
| `BF16` | Original 16-bit weights (~70 GB). Reference quality, not practical for most local setups. |
| `Q8_0` | 8-bit quantization (~35 GB). Almost indistinguishable from BF16. |
| `Q6_K`, `Q6_K_XL` | 6-bit (~28–32 GB). Very close to original. |
| `Q5_K_S/M/XL` | 5-bit (~24–28 GB). High quality, needs 24 GB+ VRAM. |
| `Q4_K_S/M/XL` | 4-bit (~20–24 GB). The classic sweet spot for most users. |
| `Q3_K_XL`, `IQ3_S`, `IQ3_XXS` | 3-bit (~13–15 GB). Good balance for 12–16 GB VRAM. |
| `Q2_K_XL`, `IQ2_*` | 2-bit (~9–12 GB). Usable, but noticeable quality loss on hard tasks. |
| `IQ1_*` | 1-bit (~7–9 GB). Last resort for very small VRAM; not recommended for tool use or agentic workflows. |
| `UD-` prefix | **Unsloth Dynamic**: important layers keep higher precision, less important ones are compressed more. Usually better quality than a plain Q4/Q3 at a similar size. |
| `MTP` | **Multi-Token Prediction** — a small separate file that speeds up generation. It is **not** a quantization; it is added next to the model. |
| `_S` / `_M` / `_XL` | Size within the same bit level: Small, Medium, eXtended Large. |
| `XXS` < `XS` < `S` < `M` < `NL` | Size order inside the IQ family (XXS is the smallest). |

<a id="what-the-installer-uses"></a>
### 11.3 What the Installer Uses

The installer currently configures **`UD-IQ4_XS`** for both the standard and abliterated variants. This is a 4-bit Unsloth Dynamic quantization: a good balance between quality, size (~32 GB for the full MoE model) and speed on systems with 32 GB RAM and 11 GB+ VRAM. It keeps roughly 99% of the original model's quality on most tasks.

If you want a different variant, you can download it manually from the same Hugging Face repositories and point Strata at it — but the installer's model preparation steps (`qwen4_split_gguf.py`, `iq_pack.py`, expert profile) are currently written for the IQ4_XS layout. Other variants are **not** wired into the installer.

<a id="quality-loss-at-a-glance"></a>
### 11.4 Quality Loss at a Glance

Based on independent tests of this model family (AIME25, GPQA-Diamond, LiveCodeBench), the approximate retention of the BF16 quality is:

| Variant | Approx. size | Quality retention |
|---|---|---|
| BF16 (original) | ~70 GB | 100% (reference) |
| IQ3_XXS / IQ3_S | ~13–15 GB | ~99% |
| Q2_K_XL / IQ2_S | ~9–12 GB | ~97% |
| IQ1_* | ~7–9 GB | Noticeably lower; avoid for reasoning/tool use |

`UD-IQ4_XS` sits above these in quality and is effectively indistinguishable from BF16 in everyday use.

<a id="mtp-multi-token-prediction"></a>
### 11.5 MTP (Multi-Token Prediction)

`MTP` is not a quantized model. It is a small companion file that lets the engine draft several tokens ahead and verify them, which can increase generation speed. If MTP is available and enabled in the run configuration, you may see a noticeable speed-up; if it is missing, the model still works, just without drafting.

[↑ Back to top](#top)

---

<a id="security-and-verification"></a>
## 🔐 **12. Security and Verification**

The installer performs several integrity and safety-related operations:

- Downloads model metadata from Hugging Face and verifies files against their advertised SHA-256 hashes and sizes.
- Uses HTTPS endpoints for GitHub and Hugging Face downloads.
- Writes build and preparation logs under `install-logs`.
- Checks hardware compatibility before proceeding.
- Does not require the user to supply API keys for the current workflow.

**Scope note:** this does not constitute a formal security audit. The installer invokes third-party package managers, build tools, upstream source code and model repositories. Review the PowerShell source and upstream licenses before running it. The script's current implementation does not provide a signed installer or a published self-hash verification mechanism.

[↑ Back to top](#top)

---

<a id="current-scope-and-future-model-support"></a>
## 🧩 **13. Current Scope and Future Model Support**

The repository name is deliberately not tied to Qwen4. The present script, however, has a fixed model selector and model-specific preparation steps (`qwen4_split_gguf.py`, `iq_pack.py`, Qwen4 expert profile generation and Qwen4 configuration).

Adding another model family will require validating its architecture, GGUF layout, tokenizer, pack-generation workflow, expert profile, runtime arguments and vision support (if applicable). A generic "all GGUF models supported" claim would be inaccurate at this stage.

[↑ Back to top](#top)

---

<a id="frequently-asked-questions"></a>
## ❓ **14. Frequently Asked Questions**

### Does this require AVX2?

No. The engine is configured with `STRATA_ISA_FLOOR=avx`. The CPU must still support AVX.

### Does this run on an Intel Xeon E5 v2?

The installer is designed to support AVX-only CPUs, including older platforms, provided the rest of the hardware requirements are met. GPU architecture, driver/CUDA compatibility, RAM and available disk space still apply.

### Can I use an AMD CPU?

The script checks CPU instruction flags rather than requiring an Intel CPU brand. However, only tested configurations should be considered validated. Report the exact CPU model when submitting compatibility feedback.

### Can I use an AMD or Intel GPU?

Not with the current installer configuration. It explicitly detects NVIDIA GPUs with `nvidia-smi` and builds the CUDA backend.

If you want to run these GGUF files on an AMD GPU:

- **RDNA2+ (RX 6000/7000/9000):** use Strata's official AMD installer or Terminal, which ships HIP packages for these architectures.
- **Polaris / GCN (RX 580 and older):** Strata does not support gfx803 on Windows. Use **llama.cpp with Vulkan** (`-DGGML_VULKAN=ON`) on the same model files — it is the tested path for these cards.

### Can I use a GPU older than RTX 20-series?

The current script requires compute capability 7.5 (`sm_75`) or newer. `-Force` bypasses the check but does not add hardware support.

### Does the installer support models other than Qwen4?

Not in the current version. The project is intended to grow beyond the initial Qwen4 implementation, but other model families need model-specific integration and testing first.

### Does it install both model variants by default?

If run interactively, the installer asks you to choose. With `-Model both`, it prepares both variants. Only one model can run at a time on the configured port.

### Where are the logs?

Under the generated build directory:

```text
<build folder>\install-logs\
```

The installer creates separate logs for CMake configuration/build, Python package installation, model preparation and related steps.

### What if installation fails?

Read the last relevant log in `install-logs`, correct the reported issue and run the installer again. The script reuses completed steps and resumes eligible downloads.

### Does the generated server expose an API?

The launcher starts Strata's server and reports its local `/v1` endpoint when ready. The default port is `8080`; change it with `-Port`.

### Is image input always available?

No. The installer attempts to obtain the vision component. If it is unavailable, it warns that picture input will not be configured.

[↑ Back to top](#top)

---

<a id="known-issues"></a>
## 🐛 **15. Known Issues**

See [KNOWN_ISSUES.md](KNOWN_ISSUES.md) for the current list.

Known constraints in the current implementation:

- Only the two Qwen4-35B-A3B variants are wired into the model selector.
- NVIDIA CUDA is the only configured GPU backend.
- AMD GPUs are not supported by this installer. The CUDA backend is the only configured path; AMD users should use Strata's official AMD packages (RDNA2+) or llama.cpp Vulkan (older cards).
- RX 580 / Polaris (gfx803) is not supported by Strata on Windows at all. There is no official ROCm/HIP path for this architecture.
- The installer requires `nvidia-smi` and compute capability 7.5 or newer.
- A GPU with less than 11 GB VRAM may leave more expert data in system RAM and reduce performance.
- AVX-only CPU-side work may be slower than on AVX2 systems.
- Vision support is optional and depends on successfully obtaining the vision executable.
- Dependency installation may require a restart before newly installed tools are visible.
- The script's `-Force` switch bypasses hardware/disk gates; it does not guarantee successful execution on unsupported hardware.

[↑ Back to top](#top)

---

<a id="download-options"></a>
## 📥 **16. Download Options**

### 1. PowerShell installer

The primary distribution is the source PowerShell script:

`install-strata-qwen4-avx.ps1`

Run it from PowerShell as shown in [Quick Start](#quick-start).

### 2. Source code

Clone the repository:

```powershell
git clone https://github.com/FirstEverTech/Strata-AVX-Installer.git
cd Strata-AVX-Installer
```

No prebuilt engine binary is included. The installer builds Strata on the target PC.

[↑ Back to top](#top)

---

<a id="contributing"></a>
## 🤝 **17. Contributing**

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
## 📄 **18. License**

The installer repository is licensed under the MIT License; see [LICENSE.txt](LICENSE.txt). Strata and other third-party components remain subject to their own licenses. Model weights are distributed by their respective publishers under their own terms; this repository does not relicense them.

[↑ Back to top](#top)

---

<a id="acknowledgments"></a>
## 🙏 **19. Acknowledgments**

- [Niko1221 / Strata](https://github.com/Niko1221/Strata) — inference engine.
- [Unsloth](https://huggingface.co/unsloth) — standard Qwen4 GGUF model source.
- [SC117](https://huggingface.co/SC117) — abliterated model source.
- [Hugging Face](https://huggingface.co/) — model hosting and file metadata.
- Microsoft, NVIDIA, Python and the open-source build-tool maintainers.

[↑ Back to top](#top)

---

<a id="important-links"></a>
## 🔗 **20. Important Links**

- [Repository](https://github.com/FirstEverTech/Strata-AVX-Installer)
- [Releases](https://github.com/FirstEverTech/Strata-AVX-Installer/releases)
- [Issues](https://github.com/FirstEverTech/Strata-AVX-Installer/issues)
- [Discussions](https://github.com/FirstEverTech/Strata-AVX-Installer/discussions)
- [Strata upstream](https://github.com/Niko1221/Strata)
- [Strata releases](https://github.com/Niko1221/Strata/releases)
- [Hugging Face model: standard](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF)
- [Hugging Face model: abliterated](https://huggingface.co/SC117/Qwen4-35B-A3B-abliterated-UD-GGUF)

[↑ Back to top](#top)

---

<a id="author--contact"></a>
## 🧑‍💻 **21. Author & Contact**

**Marcin Grygiel — FirstEverTech**

- GitHub: [FirstEverTech](https://github.com/FirstEverTech)
- Website: [firstever.tech](https://www.firstever.tech)
- LinkedIn: [Marcin Grygiel](https://www.linkedin.com/in/marcin-grygiel)

---

[↑ Back to top](#top)
