<p align="left">
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md">🇬🇧 English</a> |
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md">🇵🇱 Polski</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=de&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md">🇩🇪 Deutsch</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=fr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md">🇫🇷 Français</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=es&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md">🇪🇸 Español</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=pt&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md">🇧🇷 Português</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=nl&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md">🇳🇱 Nederlands</a>
  <br>
  <a href="https://translate.google.com/translate?sl=en&tl=zh-CN&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md">🇨🇳 中文</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ja&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md">🇯🇵 日本語</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ko&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md">🇰🇷 한국어</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=it&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md">🇮🇹 Italiano</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=tr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md">🇹🇷 Türkçe</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ar&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md">🇸🇦 العربية</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=hi&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md">🇮🇳 हिन्दी</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ru&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md">🇷🇺 Русский</a>
</p>

# Strata AVX vs Magnitude: Head-to-Head on Identical Hardware

**TL;DR: On the exact same 2013 Xeon E5-1680 v2 (AVX @ 4.38 GHz) + RTX 4070 Ti + 32 GB DDR3 and the same Qwen4-35B-A3B (UD-IQ4_XS) weights, Strata 0.2.33 delivers 122.3 t/s decode and 3867 t/s prefill at 8K context. Magnitude 0.3.36 delivers 33.7 t/s decode and 2141 t/s prefill. That is 3.63× faster decode and 1.81× faster prefill for Strata. Real-world response latency for a short greeting was ~0.6 s on Strata versus ~5.3 s on Magnitude.**

---

## Why This Comparison Exists

On 17 December 2026 a discussion started on the upstream Strata issue tracker. One user pointed out that Magnitude requires no compilation and “just works.” That is a fair and important point — convenience matters.

I therefore installed Magnitude 0.3.36 on the same machine that already runs Strata AVX Installer, loaded the identical model file, and ran both the built-in benchmark and live generation tests.

This is not a marketing exercise. It is a controlled measurement on one specific hardware configuration so that owners of AVX-only systems can make an informed choice.

---

## Test Platform

| Component | Specification |
|---|---|
| CPU | Intel Xeon E5-1680 v2 (Ivy Bridge-EP, 2013), overclocked to 4.38 GHz, **AVX only** (no AVX2) |
| GPU | NVIDIA GeForce RTX 4070 Ti 12 GB |
| RAM | 32 GB DDR3-2333 (quad-channel) |
| Model | Qwen4-35B-A3B GGUF, quant **UD-IQ4_XS** |
| Context | 8K / 128K (benchmark) and live chat |
| Engines | Strata 0.2.33 (built by Strata AVX Installer 2026.12.0001) vs Magnitude 0.3.36 (app) |

The Strata binary was compiled with `STRATA_ISA_FLOOR=avx` and full NVIDIA CUDA support. Magnitude was used as distributed — zero extra compilation steps.

---

## Synthetic Benchmark Results (8K Context)

| Metric | Strata 0.2.33 (AVX) | Magnitude 0.3.36 | Ratio |
|---|---:|---:|---:|
| **Decode speed** | **122.3 t/s** | 33.7 t/s | **3.63×** |
| **Prefill speed** | **3867.3 t/s** | 2141.0 t/s | **1.81×** |

![Benchmark Head-to-Head](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/News_Benchmark.jpg)

Full machine-readable results and additional community submissions live in [issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1).

---

## Real-World Latency (Live Generation)

Three representative prompts were run on both engines under identical conditions.

| Prompt | Strata wall-clock | Magnitude wall-clock | Notes |
|---|---:|---:|---|
| Simple greeting (“Hi!”) | ~0.6 s | ~5.3 s | Short response, TTFT dominant on Magnitude |
| Complete Python directory-scanner script (stdlib only) | ~23 s (1 461 tokens @ ~63 t/s) | ~163 s (5 945 tokens @ ~37 t/s) | Longer generation; quality of both answers was high |
| Weekend Win10→Win11 + M365 migration plan (Markdown table) | ~13 s (1 020 tokens @ ~78 t/s) | ~77 s (2 482 tokens @ ~39 t/s) | Structured output; both produced usable tables |

Approximate English / Polish token throughput observed in live chat:

| Engine | English words/s | Polish words/s |
|---|---:|---:|
| Strata 0.2.33 | ~92–95 | ~49–61 |
| Magnitude 0.3.36 | ~25–26 | ~13–17 |

The quality of the generated code and the migration plan was comparable. The decisive difference was speed.

---

## Context Scaling (Strata only)

Strata remains usable far beyond the 8K test point. On the same hardware the decode curve stays relatively flat until ~512K, after which a sharper drop appears (likely memory-pressure related on a 32 GB system):

| Context | Decode t/s | Prefill t/s |
|---:|---:|---:|
| 64K | 125 | 3633 |
| 128K | 118 | 3820 |
| 256K | 111 | 3069 |
| 512K | 107 | 1846 |
| 640K | 78 | 1506 |
| 1M | 39 | 983 |

![Context scaling](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/Context%20Scaling.png)

---

## What the Numbers Mean in Practice

- **Convenience** – Magnitude wins. Download, install, run. No Visual Studio, no CUDA toolkit, no compilation.
- **Raw throughput on AVX-only hardware** – Strata wins by a wide margin when the engine is compiled specifically for AVX + CUDA.
- **Interactive feel** – A 3–4× difference in decode speed is immediately noticeable in chat. Waiting five seconds for a one-line greeting versus half a second changes the experience.
- **Fairness note** – Magnitude’s underlying backend is not named in the app UI. The comparison is therefore “Strata (AVX-tuned) versus Magnitude as shipped,” not versus a hypothetical AVX-tuned Magnitude build.

---

## Conclusion

If your priority is the absolute lowest friction to get a local 35B model running, Magnitude is an excellent choice.

If your priority is maximum tokens per second on hardware that only has AVX (the very reason Strata AVX Installer exists), the numbers are unambiguous: on this 13-year-old Xeon + modern GPU combination, Strata delivers roughly 3.6× higher generation speed and almost 2× higher prefill speed.

Both tools have a place. Choose according to whether you value setup time or sustained inference speed more.

---

*Author: Marcin Grygiel aka FirstEver ([LinkedIn](https://www.linkedin.com/in/marcin-grygiel))*  
*Test date: 17 December 2026*  
*Full benchmark log: [FirstEverTech/Strata-AVX-Installer#1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1)*
