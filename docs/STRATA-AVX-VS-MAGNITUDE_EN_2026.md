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

**TL;DR: On the same machine (Xeon E5-1680 v2, AVX only, 4.38 GHz + RTX 4070 Ti 12 GB + 32 GB DDR3) and the same GGUF file (Qwen4-35B-A3B, UD-IQ4_XS), the same benchmark (v1.2.1, mode quick, 8K prompt, 128K context window) gives Strata 0.2.33 a decode speed of 122.2 t/s and a prefill speed of 3867.3 t/s, versus 33.7 t/s and 1781.0 t/s for Magnitude 0.3.36 (3.63× and 2.17×). In three live chat prompts (one run each) the per-token decode speed ratio was 3.53×, 1.71× and 2.00×. For a short greeting (“Hi!”) the reasoning phase shown in the chat UI took 0.3 s on Strata versus 5.2 s on Magnitude. Total times for the longer prompts differ by more than the decode ratio (~7× and ~5.9×), mostly because Magnitude generated 2.4–4.1× more tokens. Single system, four runs per benchmark size, one run per live prompt: treat all figures as indicative.**

---

## Why This Comparison Exists

On 17 December 2026 a discussion started on the upstream Strata issue tracker. One user pointed out that Magnitude requires no compilation and “just works.” That is a fair and important point — convenience matters.

I therefore installed Magnitude 0.3.36 on the same machine that already runs Strata AVX Installer, loaded the same GGUF file, and ran the same benchmark on both engines plus three live generation prompts.

This is a single-system measurement, not a controlled laboratory study. Its purpose is to give owners of AVX-only systems concrete numbers, together with a list of what was and was not recorded (see [Limitations](#limitations--what-was-not-recorded)).

---

## Test Platform

| Component | Specification |
|---|---|
| CPU | Intel Xeon E5-1680 v2 (Ivy Bridge-EP, 2013), overclocked to 4,375 MHz, **AVX only** (no AVX2). The benchmark report prints the Intel brand string “@ 3.00GHz” (base clock) |
| Motherboard | ASUS P9X79 Pro (Intel X79, PCIe 3.0) |
| GPU | ASUS TUF Gaming GeForce RTX 4070 Ti 12 GB GDDR6X OC, overclocked (+160 / +1850 MHz); reported by the benchmark: 12282 MB, driver 621.47, compute capability 8.9 |
| RAM | 32 GB DDR3, 4 modules, quad-channel, 2333 MHz CL10-11-11-28 CR2 (Corsair Vengeance DDR3-2400 kit). The benchmark report prints 1866 MHz, which is a Windows misreading |
| OS | Windows 11 |
| Model | Qwen4-35B-A3B GGUF, quant **UD-IQ4_XS** (same file for both engines) |
| Benchmark | `strata_benchmark.py` v1.2.1, mode `quick` (1K and 8K prompts, 4 runs each: 2 cold + 2 warm), context window 131072 tokens (128K), speeds from the engine clock |
| Live tests | 3 prompts, 1 run each, 17 December 2026 |
| Engines | Strata 0.2.33 (built by Strata AVX Installer 2026.12.0001) vs Magnitude 0.3.36 (as distributed) |

The Strata binary was compiled with `STRATA_ISA_FLOOR=avx` and NVIDIA CUDA support (CUDA Toolkit 13.5). Magnitude was used as distributed, with no extra compilation steps. Driver 621.47 was used for both 17 December runs.

---

## Synthetic Benchmark Results (8K Prompt, 128K Context Window)

Both engines were measured with the same benchmark: `strata_benchmark.py` v1.2.1, mode `quick` (1K and 8K prompts, 4 runs each: 2 cold + 2 warm), context window 131072 tokens (128K). Speeds are taken from the engine clock (decode = generated tokens ÷ engine decode time). The tool's *Score* line is used for the headline figures. Checked against the per-run lines, it is the median of the four runs for decode and the mean of the two cold runs for prefill (warm runs hit the prompt cache, so their prefill figures are not meaningful).

| 8K prompt, *Score* | Strata 0.2.33 (AVX) | Magnitude 0.3.36 | Ratio |
|---|---:|---:|---:|
| **Decode speed** | **122.2 t/s** | 33.7 t/s | **3.63×** |
| **Prefill speed** | **3867.3 t/s** | 1781.0 t/s | **2.17×** |

| 1K prompt, *Score* | Strata 0.2.33 (AVX) | Magnitude 0.3.36 | Ratio |
|---|---:|---:|---:|
| Decode speed | 123.6 t/s | 32.7 t/s | 3.78× |
| Prefill speed | 1852.5 t/s | 749.5 t/s | 2.47× |

The tool's *Best* line (best single run, 8K prompt) gives decode 123.5 vs 41.1 t/s (3.00×) and prefill 3872.3 vs 2141.0 t/s (1.81×).

Per-run values, 8K prompt (as printed by the tool):

| Run | Strata decode | Strata prefill | Magnitude decode | Magnitude prefill |
|---|---:|---:|---:|---:|
| cold 1 | 114.4 t/s | 3872.3 t/s | 30.9 t/s | 1420.9 t/s |
| cold 2 | 123.5 t/s | 3862.3 t/s | 27.3 t/s | 2141.0 t/s |
| warm 1 | 122.2 t/s | n/a (prompt cached) | 36.5 t/s | n/a (prompt cached) |
| warm 2 | 122.3 t/s | n/a (prompt cached) | 41.1 t/s | n/a (prompt cached) |

Strata's two cold prefill runs differ by 0.3%; Magnitude's differ by 1.5× (1420.9 vs 2141.0 t/s). Decode ranged 114.4–123.5 t/s on Strata and 27.3–41.1 t/s on Magnitude. Runs were made on 17 December 2026 at 03:23:35 UTC (Strata) and 13:28:13 UTC (Magnitude).

| Strata 0.2.33 benchmark output | Magnitude 0.3.36 benchmark output |
|:---:|:---:|
| ![Strata benchmark output](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/Benchmark_Strata_20261217.png) | ![Magnitude benchmark output](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/Benchmark_Magnitude_20261217.png) |

![Benchmark Head-to-Head](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/News_Benchmark.jpg)

Full machine-readable results and additional community submissions live in [issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1).

---

## Live Tests (Latency, Throughput, Total Time)

Three prompts were run once on each engine: a short greeting (“Hi!”), a complete Python directory-scanner script (standard library only), and a weekend Win10→Win11 + M365 migration plan (Markdown table). All values below are copied from the published logs ([Strata](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/TEST_STRATA_LOG.md), [Magnitude](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/TEST_MAGNITUDE_LOG.md)) unless marked *derived*. *(A separate side-by-side prompt log was lost during a system reboot before archiving; this section relies only on the preserved logs.)*

**Reasoning phase (“Thought” time shown by each chat UI):**

| Prompt | Strata 0.2.33 | Magnitude 0.3.36 |
|---|---:|---:|
| Simple greeting (“Hi!”) | **0.3 s** | **5.2 s** |
| Python directory-scanner script | 1.6 s | 109.3 s |
| Migration plan (Markdown table) | 0.8 s | 39.1 s |

**Output length, decode speed and total time:**

| Prompt | Metric | Strata 0.2.33 | Magnitude 0.3.36 | Ratio |
|---|---|---:|---:|---:|
| “Hi!” | Output tokens | 48 | 118 | 2.5× |
| “Hi!” | Decode speed | 70.6 t/s | 20 t/s | 3.53× |
| “Hi!” | Total time | ≈0.7 s *(derived)* | 8.3 s (TTFT 2.4 s) | — |
| Script | Output tokens | 1,461 | 5,945 | 4.07× |
| Script | Decode speed | 63.2 t/s | 37 t/s | 1.71× |
| Script | Total time | ≈23 s *(derived)* | 163.2 s (TTFT 1.5 s) | ≈7.1× |
| Migration plan | Output tokens | 1,020 | 2,482 | 2.43× |
| Migration plan | Decode speed | 77.9 t/s | 39 t/s | 2.00× |
| Migration plan | Total time | ≈13 s *(derived)* | 76.9 s (TTFT 12.5 s) | ≈5.9× |

*Derived* = output tokens ÷ decode speed. The Strata log records only token count and tok/s; it contains no total time and no TTFT, so TTFT cannot be compared between the engines. Token counts are as reported by each application.

**How to read these numbers:**

- The like-for-like engine comparison is decode speed per token: 3.53×, 1.71× and 2.00×. On the two long generations it is 1.7–2.0×.
- The larger total-time ratios (≈7.1× and ≈5.9×) combine decode speed with a different amount of generated text. With identical weights, Magnitude produced 2.4–4.1× more tokens and spent far longer in its reasoning phase. The logs do not show why (system prompt, chat template and sampling settings of the two front-ends were not compared).
- For the migration plan the Magnitude log shows a prefill of 6,073 tokens at 488 t/s with 271 tokens cached, which accounts for the 12.5 s TTFT.
- Strata's live decode speed (63.2–77.9 t/s) is well below its benchmark score (122.2 t/s); the cause was not investigated. Magnitude's live decode speed on the long prompts (37–39 t/s) is in line with its warm benchmark runs (36.5 and 41.1 t/s) and above its cold runs (30.9 and 27.3 t/s).

### Full Live Chat Transcripts & Screenshots

The complete live-test transcripts (prompts, reasoning / *Thought* blocks, responses and per-prompt metrics) are published in the repository so every run can be inspected. The only change made to them is the removal of one stray `[cite: N]` marker at the end of each file.

| Strata AVX (0.2.33) | Magnitude (0.3.36) |
|:---:|:---:|
| ![Strata 0.2.33 live test screenshot](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/Test_Strata.png) | ![Magnitude 0.3.36 live test screenshot](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/Test_Magnitide.png) |
| **Chat log:** [TEST_STRATA_LOG.md](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/TEST_STRATA_LOG.md) | **Chat log:** [TEST_MAGNITUDE_LOG.md](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/TEST_MAGNITUDE_LOG.md) |

### Response Quality

Response quality was not scored. What was checked:

- **Python script:** both scripts were executed afterwards on the same directory tree and printed identical totals (51,880 files, 1,254.05 MB). Both are functionally correct on this check. Magnitude's script is more elaborate (argparse options, bounded heap for the largest files, size per extension); Strata's is simpler.
- **Migration plan:** both engines produced a four-phase plan with three tasks, duration, risk and mitigation per phase. Strata's output contains one stray CJK token (“迁移”) inside an English sentence; no such token appears in Magnitude's output.

Conclusion for these three prompts: no quality difference that would change the practical outcome was observed, but one run per prompt is not enough to show equal quality, or to rule out an effect of the AVX build.

---

## Context Scaling (Strata only)

Measured separately on 15 December 2026 with `strata_benchmark.py` 1.0.3 (mode `quick`, 8K prompt, 4 runs per size), Strata **0.2.31**, engine 0.1.80, installer 2026.12.0001, NVIDIA driver 621.47, Windows 11. The context window was changed in the tray menu between runs. Decode stays within 82–95% of the 64K value up to 512K, then drops sharply:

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

> The 128K row (8K prompt, 128K window) and the headline benchmark above use the same prompt and window settings, but come from different Strata versions, benchmark script versions and days (0.2.31 / 1.0.3 on 15 December vs 0.2.33 / 1.2.1 on 17 December). The differences are −3.3% for decode (118.2 vs 122.2 t/s) and −1.2% for prefill (3,820 vs 3,867.3 t/s). They cannot be attributed to run-to-run variation alone.
>
> RAM usage was not recorded during the scaling runs, so the cause of the drop above 512K is not established; swapping on a 32 GB system is a candidate.

![Context scaling](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/Context%20Scaling.png)

---

## Limitations / What Was Not Recorded

- One system, one model file, four benchmark runs per size (2 cold + 2 warm), one run per live prompt. Run-to-run spread is visible in the min–max columns but was not otherwise estimated.
- Offload configuration of both engines (layers / experts on GPU vs CPU), KV-cache type, flash attention, thread count, batch sizes.
- Sampling settings and reasoning (thinking) settings of both front-ends; system prompts of both front-ends.
- Magnitude's benchmark report could not detect the quantization (“quant -”) and identifies the model as `local:qwen4-35b-a3b-iq4_xs:177c4638b254`. Both engines loaded the same GGUF file (confirmed by the maintainer); the report itself contains no file hash.
- RAM usage during the context-scaling runs.
- Magnitude's underlying backend is not named in the app UI, so the comparison is “Strata (AVX-tuned) versus Magnitude as shipped”, not versus a hypothetical AVX-tuned Magnitude build.

---

## What the Numbers Mean in Practice

* **Convenience** – Magnitude wins. Download, install, run. No Visual Studio, no CUDA toolkit, no compilation.
* **Per-token speed on this AVX-only system** – Strata was faster in every measurement: 3.63× (synthetic decode benchmark) and 1.7–3.5× (live decode speed).
* **Time to a finished answer** – on the two long prompts Strata finished in ≈1/7 and ≈1/6 of Magnitude's time. Roughly 2× of that comes from decode speed; the rest comes from Magnitude generating more tokens and from its longer reasoning phase.
* **Short replies** – for “Hi!” the reasoning phase took 0.3 s on Strata versus 5.2 s on Magnitude (Magnitude's total was 8.3 s, including a 2.4 s TTFT).
* **Response quality** – no practical difference was observed in three prompts (see [Response Quality](#response-quality)); this is not a scored evaluation.

---

## Conclusion

If your priority is the lowest friction to get a local 35B model running, Magnitude is an easy starting point.

If your priority is tokens per second on hardware that only has AVX (the reason Strata AVX Installer exists), then on this Xeon E5-1680 v2 + RTX 4070 Ti system Strata 0.2.33 decoded 3.63× faster in the synthetic benchmark (122.2 vs 33.7 t/s) and 1.7–3.5× faster in live chat, with 2.17× higher prefill speed in the benchmark. Results come from one system with the limitations listed above, and community submissions in [issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1) are the way to confirm or contradict them.

Both tools have a place. Choose according to whether you value zero-setup convenience or sustained inference speed more.

---

*Author: Marcin Grygiel aka FirstEver ([LinkedIn](https://www.linkedin.com/in/marcin-grygiel))*  
*Test dates: 17 December 2026 (benchmark and live tests), 15 December 2026 (context scaling)*  
*Full benchmark log: [FirstEverTech/Strata-AVX-Installer#1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1)*
*Corrections, 18 December 2026: prefill ratio corrected from 1.81× to 2.17× (the earlier figure compared Strata's score with Magnitude's best single run); Strata decode corrected from 122.3 to 122.2 t/s as printed by the tool; “Hi!” timings unified to the reasoning-phase values from the logs; both engines were measured with the same benchmark v1.2.1.*
