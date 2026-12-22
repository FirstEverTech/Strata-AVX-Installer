# Strata Performance Chart

Latest Update = 2026-12-22

Speed of the Strata engine per Strata release, as measured with the [Strata AVX Installer](https://github.com/FirstEverTech/Strata-AVX-Installer). The installer reads this table: a version passes the performance check with at least 95% of the best **Decode 8k** among the rows that have a measured value for the GPU backend of the PC (CUDA or ROCm).

## Test setup

Every row is measured the same way:

- Model: [Qwen4 35B A3B (IQ4_XS)](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF), `qwen4-35b-a3b`, `UD-IQ4_XS`, context 128K.
- Benchmark: the built-in `strata_benchmark.py` 1.4.1 (mode `quick`, 8k test), run 5 times in a row on one loaded model; each value is the **mean of 5 runs** (Decode = tokens/s of generation, Prefill = tokens/s of prompt processing).
- PC: NVIDIA GeForce RTX 4070 Ti, Strata AVX build (`STRATA_ISA_FLOOR=avx`).
- `?` = not tested yet (or the run was not complete). Such a row is ignored by the performance check.
- Driver Version: the GPU driver installed during the measurement. GPU Runtime: `CUDA x.y` (NVIDIA) or `ROCm` (AMD Radeon).

## Results

| Strata Version | Strata Engine | Driver Version | GPU Runtime | Decode 8k (t/s) | Prefill 8k (t/s) |
|----------------|---------------|----------------|-------------|-----------------|------------------|
| [0.2.38](https://github.com/Niko1221/Strata/releases/tag/v0.2.38) | 0.1.90 | 621.47 | CUDA 13.5 | 123.2 | 4251.9 |
| [0.2.37](https://github.com/Niko1221/Strata/releases/tag/v0.2.37) | 0.1.89 | 621.47 | CUDA 13.5 | 124.3 | 4253.6 |
| [0.2.36.1](https://github.com/Niko1221/Strata/releases/tag/v0.2.36.1) | 0.1.88 | 621.47 | CUDA 13.5 | 134.2 | 3913.4 |
| [0.2.36](https://github.com/Niko1221/Strata/releases/tag/v0.2.36) | 0.1.87 | 621.47 | CUDA 13.5 | 134.9 | 3817.0 |
| [0.2.35](https://github.com/Niko1221/Strata/releases/tag/v0.2.35) | 0.1.85 | 621.47 | CUDA 13.5 | 132.6 | 3861.1 |
| [0.2.34](https://github.com/Niko1221/Strata/releases/tag/v0.2.34) | 0.1.84 | 621.47 | CUDA 13.5 | 134.5 | 3823.0 |
| [0.2.33](https://github.com/Niko1221/Strata/releases/tag/v0.2.33) | 0.1.83 | 621.47 | CUDA 13.5 | 133.3 | 3857.6 |
| [0.2.32](https://github.com/Niko1221/Strata/releases/tag/v0.2.32) | 0.1.81 | 621.47 | CUDA 13.5 | 134.8 | 3904.8 |
| [0.2.31](https://github.com/Niko1221/Strata/releases/tag/v0.2.31) | 0.1.80 | 621.47 | CUDA 13.5 | 132.7 | 3849.2 |
| [0.2.30](https://github.com/Niko1221/Strata/releases/tag/v0.2.30) | 0.1.79 | 621.47 | CUDA 13.5 | 132.9 | 3851.4 |
| [0.2.29](https://github.com/Niko1221/Strata/releases/tag/v0.2.29) | 0.1.77 | 621.47 | CUDA 13.5 | 133.7 | 3885.9 |
| [0.2.28](https://github.com/Niko1221/Strata/releases/tag/v0.2.28) | 0.1.75.0 | 621.47 | CUDA 13.5 | 137.5 | 3832.3 |
| [0.2.27](https://github.com/Niko1221/Strata/releases/tag/v0.2.27) | 0.1.74.2 | 621.47 | CUDA 13.5 | 132.0 | 3619.6 |
