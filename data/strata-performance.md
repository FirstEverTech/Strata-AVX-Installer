# Strata Performance Chart

Latest Update = 2026-12-21

Speed of the Strata engine per Strata release, as measured with the [Strata AVX Installer](https://github.com/FirstEverTech/Strata-AVX-Installer). The installer reads this table: option **[2] Fastest version** picks the release with the best **Decode 8k** among the rows that have a measured value for the GPU backend of the PC (CUDA or ROCm).

## Test setup

Every row is measured the same way:

- Model: [Qwen4 35B A3B (IQ4_XS)](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF), `qwen4-35b-a3b`, `UD-IQ4_XS`, context 128K.
- Benchmark: the built-in `strata_benchmark.py` (tray menu: Run LLM Benchmark), the 8k test size. Decode and Prefill are the medians the benchmark reports as its score.
- PC: NVIDIA GeForce RTX 4070 Ti, Strata AVX build (`STRATA_ISA_FLOOR=avx`).
- `?` = not tested yet. Such a row is ignored by the "fastest" choice.
- Driver Version: the GPU driver installed during the measurement. GPU Runtime: `CUDA x.y` (NVIDIA) or `ROCm x.y` (AMD Radeon).

## Results

| Strata Version | Strata Engine | Driver Version | GPU Runtime | Decode 8k (t/s) | Prefill 8k (t/s) |
|----------------|---------------|----------------|-------------|-----------------|------------------|
| [0.2.36.1](https://github.com/Niko1221/Strata/releases/tag/v0.2.36.1) | 0.1.88 | 621.47 | CUDA 13.5 | 125.8 | 2402.8 |
| [0.2.36](https://github.com/Niko1221/Strata/releases/tag/v0.2.36) | 0.1.87 | 621.47 | CUDA 13.5 | 83.0 | 1683.6 |
| [0.2.35](https://github.com/Niko1221/Strata/releases/tag/v0.2.35) | 0.1.85 | 621.47 | CUDA 13.5 | 127.8 | 2405.1 |
| [0.2.34](https://github.com/Niko1221/Strata/releases/tag/v0.2.34) | 0.1.84 | 621.47 | CUDA 13.5 | 127.2 | 2402.8 |
| [0.2.33](https://github.com/Niko1221/Strata/releases/tag/v0.2.33) | 0.1.83 | 621.47 | CUDA 13.5 | 121.6 | 2426.3 |
| [0.2.32](https://github.com/Niko1221/Strata/releases/tag/v0.2.32) | ? | 621.47 | CUDA 13.5 | ? | ? |
| [0.2.31](https://github.com/Niko1221/Strata/releases/tag/v0.2.31) | ? | 621.47 | CUDA 13.5 | ? | ? |
| [0.2.30](https://github.com/Niko1221/Strata/releases/tag/v0.2.30) | ? | 621.47 | CUDA 13.5 | ? | ? |
| [0.2.29](https://github.com/Niko1221/Strata/releases/tag/v0.2.29) | ? | 621.47 | CUDA 13.5 | ? | ? |
| [0.2.28](https://github.com/Niko1221/Strata/releases/tag/v0.2.28) | ? | 621.47 | CUDA 13.5 | ? | ? |
| [0.2.27](https://github.com/Niko1221/Strata/releases/tag/v0.2.27) | 0.1.74.2 | 621.47 | CUDA 13.5 | 128.4 | 2417.8 |
