# Changelog

All notable changes to **Strata AVX Installer** are documented in this file.

The format is inspired by [Keep a Changelog](https://keepachangelog.com/en/1.1.0). Until tagged releases are published, changes may be recorded under `Unreleased`.

## [Unreleased]

### Added
- Initial public repository documentation.
- Windows PowerShell installer for building Strata with `STRATA_ISA_FLOOR=avx` and NVIDIA CUDA.
- Hardware checks for Windows x64, CPU AVX/AVX2 flags, NVIDIA GPU, VRAM, RAM, PCIe link and disk space.
- Dependency detection and installation through `winget`.
- Model setup for Qwen4-35B-A3B UD-IQ4_XS and its abliterated variant.
- Resumable Hugging Face downloads with file size and SHA-256 verification.
- Model trunk preparation, expert pack generation and expert profile creation.
- Per-model JSON run configurations and desktop launcher files.
- Colour-coded launcher output and local server readiness display.
- Documentation for requirements, parameters, installation layout, security scope and known limitations.

### Notes
- Installer version embedded in the initial script: `1.0`.
- Tested design metadata embedded in the script: Strata `v0.2.28`, engine `0.1.75.0`, CUDA Toolkit `13.5` (2026-12-06).
- Only the two Qwen4-35B-A3B model variants are currently integrated.
- No prebuilt Strata engine binaries are distributed by this repository.

---

## Release history

No tagged public releases have been recorded yet. Add a dated/versioned section here when the first GitHub Release is published.
