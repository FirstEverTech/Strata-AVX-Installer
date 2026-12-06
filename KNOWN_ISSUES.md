# Known Issues and Limitations

This document describes known limitations of the current installer implementation. It is not a guarantee that every listed condition will occur on every system.

## 1. Model coverage is currently Qwen4-specific

The current `-Model` selector supports only:

- Qwen4-35B-A3B UD-IQ4_XS.
- Qwen4-35B-A3B abliterated UD-IQ4_XS.

The model preparation code calls Qwen4-specific Strata tools and generates a Qwen4 expert profile. Other GGUF models are not automatically supported merely because they use the GGUF format.

**Workaround:** none in the current public script. Additional model families require explicit integration and validation.

## 2. NVIDIA CUDA only

The installer uses `nvidia-smi`, detects NVIDIA compute capability and configures `STRATA_ENABLE_CUDA=ON`.

AMD GPUs, Intel GPUs and non-CUDA backends are not configured.

**Workaround:** use a supported NVIDIA GPU or a separately maintained upstream build path.

## 3. GPU architecture requirement

The script checks for compute capability `sm_75` or newer. Older NVIDIA architectures fail the hardware check.

`-Force` can bypass the check, but does not add compiler or runtime support for an older architecture.

## 4. NVIDIA driver and CUDA Toolkit compatibility

The installed NVIDIA driver must support the selected CUDA Toolkit. A driver/toolkit mismatch can allow configuration or compilation to complete but prevent the engine from starting correctly.

**Workaround:** install a compatible current NVIDIA driver and rerun the installer. Check the CUDA version reported by `nvidia-smi` against the selected Toolkit.

## 5. `winget` availability and first-run PATH

Automatic installation of missing dependencies relies on `winget`. If `winget` is missing, dependencies must be installed manually.

After installing Git, Python or build tools, the current PowerShell process may not immediately see updated PATH/environment information. The script may ask for a new terminal session and another run.

## 6. Visual Studio Build Tools components

The build requires the Visual Studio 2022 C++ toolchain and CMake/Ninja components. A partial Build Tools installation may be detected but still lack a required component.

**Workaround:** use Visual Studio Installer to add the C++ workload and CMake tools, then rerun the installer.

## 7. AVX-only CPU performance

The engine is compiled with `STRATA_ISA_FLOOR=avx`; this removes the AVX2 requirement from the configured build target. It does not make AVX-only CPUs perform like newer AVX2/AVX-512 CPUs.

CPU-side expert processing, memory bandwidth and synchronization can remain limiting factors.

## 8. RAM and VRAM pressure

The installer warns below 24 GB system RAM and recommends 32 GB or more. It also warns below 11 GB VRAM.

A smaller GPU memory capacity can leave more expert data in system RAM and may reduce throughput. Insufficient available memory can prevent model startup.

## 9. Disk-space estimate is approximate

The script estimates required free space based on the selected model count. Actual usage also depends on the Strata checkout, compiler output, Python environment, CUDA Toolkit, temporary files and whether files from previous runs are retained.

**Workaround:** keep additional free space beyond the estimate.

## 10. Vision component may be unavailable

The installer attempts to obtain the Strata vision executable. If it cannot obtain it, setup continues with a warning and picture input is not configured.

## 11. Model hosting and download interruptions

Model files are fetched from Hugging Face. Availability, network stability, rate limiting and repository changes are outside this project's control.

The installer uses resumable downloads and validates file size/hash metadata. If a download repeatedly fails, inspect the corresponding log and retry later.

## 12. Upstream changes

The installer tracks Strata's latest release by default. A newer upstream release may change build options, Python requirements, model tools or runtime configuration.

For reproducible setups, specify a known Strata version with `-StrataVersion` and report the exact versions used when filing an issue.

## 13. `-Force` is not a compatibility layer

`-Force` bypasses selected hardware and disk-space gates. It does not emulate AVX, add missing CUDA features, resolve driver incompatibilities or guarantee successful model execution.

## Reporting a new issue

Include the exact command, installer version, Windows build, CPU, GPU, driver, CUDA Toolkit, RAM, free disk space and the relevant log excerpt. Remove usernames, tokens and other private information before posting logs.
