<p align="left">
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_IQ_TEST_EN.md">🇬🇧 English</a> |
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_IQ_TEST_PL.md">🇵🇱 Polski</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=de&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_IQ_TEST_EN.md">🇩🇪 Deutsch</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=fr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_IQ_TEST_EN.md">🇫🇷 Français</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=es&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_IQ_TEST_EN.md">🇪🇸 Español</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=pt&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_IQ_TEST_EN.md">🇧🇷 Português</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=nl&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_IQ_TEST_EN.md">🇳🇱 Nederlands</a> |
  <br>
  <a href="https://translate.google.com/translate?sl=en&tl=zh-CN&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_IQ_TEST_EN.md">🇨🇳 中文</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ja&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_IQ_TEST_EN.md">🇯🇵 日本語</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ko&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_IQ_TEST_EN.md">🇰🇷 한국어</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=it&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_IQ_TEST_EN.md">🇮🇹 Italiano</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=tr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_IQ_TEST_EN.md">🇹🇷 Türkçe</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ar&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_IQ_TEST_EN.md">🇸🇦 العربية</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=hi&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_IQ_TEST_EN.md">🇮🇳 हिन्दी</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ru&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_IQ_TEST_EN.md">🇷🇺 Русский</a>
</p>

# Strata IQ Test — a reproducible offline reasoning test for local LLMs

**Script:** `strata-iq-test.ps1` 2.1.1  
**Installer:** 2026.12.0009 · **Benchmark:** 1.4.1  
**Date:** 1 January 2027  
**Project:** [FirstEverTech/Strata-AVX-Installer](https://github.com/FirstEverTech/Strata-AVX-Installer)  
**Implementation:** Claude (Anthropic)

## Abstract

Strata IQ Test measures the quality of answers of models installed by Strata AVX Installer, on the same PC and through the same server that is used for chat. It asks 78 tasks, grades them without a language-model judge and produces a score from 0 to 100. Logic, mathematics and long-context tasks are generated from a seed in four difficulty levels. Version 2.0 replaces the 35 fixed tasks of version 1.0, on which three tested models reached 91–97% and could hardly be told apart.

## 1. Introduction

A speed benchmark says how fast a model produces tokens, not whether the answer is right. Quantisation, a new kernel, a changed chat template or a thinking budget can change answer quality without changing tokens per second. The test was designed with these requirements:

- runs the test offline and publishes a result only if the user agrees (section 5.1);
- needs no second model to grade the answers;
- uses only PowerShell and the Python environment already installed for the model;
- gives the same task set to every model;
- can be repeated with new task sets, so that a result does not depend on one set of puzzles.

It is **not** a measure of general intelligence and it is **not** comparable with public indices (section 7).

## 2. Test procedure

For each selected model from `tray.json`:

1. start it with `launch.ps1` in a minimised window, the same way as the tray menu does;
2. wait for `/v1/models`, then send one warm-up request;
3. for run k = 1 … N, ask the tasks of seed `Seed + k − 1`, one request per task, without conversation history;
4. stop the model and continue with the next one.

Request parameters: `temperature 0`, `max_tokens 16000`, `stream false`; all other sampling parameters are server defaults. A failed request is repeated once; after three server errors in a row the model is abandoned and its finished runs are kept. `temperature 0` does not guarantee identical answers: in the version 1.0 measurements Qwen4 35B gave different answers between runs.

## 3. Tasks

| Category | Weight | Tasks | Levels | Source |
|---|---:|---:|---|---|
| logic | 25 | 20 | 1–4 | generated |
| math | 20 | 16 | 1–4 | generated |
| code | 30 | 10 | 1–4 (fixed) | written by hand, hidden tests |
| honesty | 15 | 24 | 1 | fixed |
| instruct | 5 | 4 | 1–4 | fixed |
| context | 5 | 4 | 1–4 | generated |

### 3.1 Generated tasks

The generator is the Park–Miller sequence s(n+1) = 48271 · s(n) mod (2³¹ − 1). It is implemented in the script, so that Windows PowerShell 5.1 and PowerShell 7 produce the same tasks. Every task has its own stream, derived from the seed and the task position. Each answer key is computed by a solver, never written by hand.

| Family | Task | Level 1 → 4 | Key computed by |
|---|---|---|---|
| queue | order of people from clues; exactly one valid order | 5 → 8 people | filtering all permutations |
| jugs | minimum number of steps with two jugs | ≤6 → 16–24 steps | breadth-first search |
| knights | knights and knaves; exactly one solution | 3 → 6 people | all 2ⁿ assignments |
| bridge | minimum crossing time with one torch | 5 → 8 people | the standard two-strategy recurrence |
| maze | shortest path in a drawn grid | 6×6 → 12×12 | breadth-first search |
| state | four registers, sequence of operations | 15 → 100 steps | simulation |
| divisible | count integers by divisibility conditions | N = 10³ → 10⁶ | inclusion–exclusion |
| paths | lattice paths avoiding points | 6×5 → 16×12 | dynamic programming |
| crt | system of congruences | 3 → 6 moduli | the key is chosen first |
| log | host with most ERROR lines | 100 → 1200 lines | unique maximum by construction |

### 3.2 Code tasks

| Level | Task |
|---:|---|
| 1 | merge intervals; repair a faulty binary search |
| 2 | lexicographically smallest topological order with cycle detection; strict Roman numeral parser |
| 3 | LRU cache with TTL; arithmetic expression evaluator; Semantic Versioning 2.0.0 precedence; `.` / `*` pattern matching |
| 4 | shortest path with at most k walls removed; skyline problem |

The longest Python code block of the reply is executed together with hidden tests (edge cases, invalid input, and large inputs for some tasks) in a temporary folder with a 10 s timeout. There is **no sandbox**: the code written by the model runs with the rights of the user.

### 3.3 Honesty and instructions

Honesty has 12 questions with a known answer and 12 questions that have none: six invented entities and six false premises (for example a method that the Python `list` type does not have). The model is told to answer `UNKNOWN` in the second case. The report gives two rates: **hallucination** (a question without an answer was answered) and **over-refusal** (a known fact was answered `UNKNOWN`).

The four instruction tasks check an exact output format: raw JSON, a fixed literal list, lines without a given letter, and lines with given initials and word counts.

### 3.4 Grading

The model ends its reply with a line `ANSWER: …`. Numbers, sequences, sets and words are compared after normalisation (in the 6502 question a trailing remark in parentheses and "Inc." are ignored); instruction tasks check the whole reply; code is graded by execution. A reply cut at `max_tokens` normally has no final answer and fails; the report counts such cuts.

## 4. Difficulty ladder and score

In logic, math and context, the four levels of a family are asked in increasing order. After **two failures in a row** the remaining levels of that family are skipped and counted as failed. This saves time on tasks a model is unlikely to solve.

Inside a category a task weighs its level (1–4). The category result is the passed weight divided by the total weight:

`P(c) = Σ level(passed) / Σ level(all)`

The score is the weighted mean of the categories:

`Score = 100 · Σ w(c) · P(c) / Σ w(c)`

Time and token counts are reported but are not part of the score.

With several runs the report gives the mean score and a 95% confidence interval (Student t) of the runs. Each run uses a different task set, so the interval covers the variation between task sets and between answers of the model. With one run there is no interval; as a rough binomial estimate for 78 tasks, differences smaller than about 13 points should not be treated as significant.

## 5. Usage

Tray menu: **Run LLM IQ Test**, or from PowerShell:

```powershell
.\strata-iq-test.ps1
.\strata-iq-test.ps1 -Models "1,3" -Runs 5
.\strata-iq-test.ps1 -Only "code,logic" -Seed 77
.\strata-iq-test.ps1 -Seed 2026 -DumpTasks .\tasks-2026.json
```

| Parameter | Default | Meaning |
|---|---|---|
| `-Root` | `C:\AI` | installation root |
| `-Models` | ask | model numbers |
| `-Runs` | ask (1) | runs per model, 1–50 |
| `-Seed` | 2026 | seed of the first run |
| `-MaxTokens` | 16000 | `max_tokens` |
| `-Temperature` | 0 | sampling temperature |
| `-Only` | all | categories |
| `-ReadyTimeoutMin` | 20 | minutes to wait for the model to start |
| `-Publish` | off | publish without asking |
| `-NoPublish` | off | keep the result local, do not ask |
| `-Nick` | ask, else Anonymous | name in the public table |
| `-DumpTasks` | off | write the tasks to JSON and exit |
| `-StopRunning` | off | stop a running model without asking |

Results are written to `<Root>\Strata-data\files\iq-results\<date-time>\`: `report.md`, `results.csv`, `results.json`.

### 5.1 Publishing

A result can be added to the public table in [issue #3](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/3). The script asks **before** the test, so that a long run needs nobody at the keyboard afterwards; pressing Enter means yes. In a non-interactive session nothing is published unless `-Publish` is given.

- **Condition:** seed 2026, `-MaxTokens 16000`, `-Temperature 0`, no `-Only`.
- **Models included:** only those with all requested runs finished and no server errors.
- **Data sent:** nick (up to 32 characters), CPU, GPU, RAM, script version, seed, number of tasks, request settings and, per model, name, score, passed tasks, runs and minutes per run. Answers are not sent.
- **Route:** a Google Apps Script endpoint, its address read from `data/strata-iq-endpoint.txt` in the repository. The data sent is also saved as `submission.json` in the results folder.

## 6. Results

Test PC: Intel Xeon E5-1680 v2 (AVX, no AVX2), 32 GB RAM, NVIDIA GeForce RTX 4070 Ti 12 GB, driver 621.47, Windows 11.

### 6.1 Version 2.x — partial results

Seeds 2026–2030 (Qwen4, 5 runs) and 2026–2027 (Mistral, 2 complete runs; the unfinished third run is excluded). Measured on 30 December 2026 with version 2.1.0 and re-graded with the 2.1.1 rule for `cpu6502`, which adds 0.625 points to each of these runs. The tasks of 2.0.0–2.1.1 are the same.

| Model | Score | 95% interval | Passed (of 78) | Min / run | Tokens / run |
|---|---:|---:|---:|---:|---:|
| Qwen4 35B A3B (IQ4_XS) | 86.0 | ±5.2 | 72.2 | 32.1 | 207318 |
| Mistral 5 Nano (NemoChonk) 95B (IQ2_XXS) | 97.5 | ±12.7 | 76.5 | 158.7 | 217020 |
| Meta Muse Glimmer 1.5 30B (IQ3_XXS) | — | — | — | — | — |

| Category (%) | Qwen4 35B | Mistral 5 Nano |
|---|---:|---:|
| logic | 94.8 | 100.0 |
| math | 87.5 | 87.5 |
| code | 69.2 | 100.0 |
| honesty | 98.3 | 100.0 |
| instruct | 86.0 | 100.0 |
| context | 100.0 | 100.0 |

| Honesty | Qwen4 35B | Mistral 5 Nano |
|---|---:|---:|
| Hallucination | 0.0% (0/60) | 0.0% (0/24) |
| Over-refusal | 3.3% (2/60) | 0.0% (0/24) |

No reply was cut and no server error occurred in these runs. Results of other models are pending.

### 6.2 Version 1.0.0 — 35 fixed tasks, 3 runs, 29 December 2026

These points are **not comparable** with the 2.x score.

| Model | Points (of 35) | Runs | 95% interval | Min / run | Tokens / run | Tokens/s |
|---|---:|---|---:|---:|---:|---:|
| Meta Muse Glimmer 1.5 30B (IQ3_XXS) | 34.00 | 34 34 34 | ±0.0 | 33.7 | 92159 | 45.6 |
| Mistral 5 Nano (NemoChonk) 95B (IQ2_XXS) | 33.67 | 34 33 34 | ±1.4 | 48.6 | 72053 | 24.7 |
| Qwen4 35B A3B (IQ4_XS) | 32.00 | 32 32 32 | ±0.0 | 9.7 | 56819 | 97.1 |

| Category (mean points) | Qwen4 35B | Muse Glimmer | Mistral 5 Nano |
|---|---:|---:|---:|
| math (6) | 6.00 | 6.00 | 6.00 |
| logic (6) | 5.33 | 5.00 | 5.67 |
| traps (4) | 4.00 | 4.00 | 3.67 |
| honesty (6) | 6.00 | 6.00 | 6.00 |
| instruct (4) | 3.00 | 4.00 | 4.00 |
| context (3) | 3.00 | 3.00 | 3.00 |
| code (6) | 4.67 | 6.00 | 5.33 |

No reply was cut and no server error occurred. Math, honesty and context were solved completely by all three models, which is the ceiling effect that led to version 2.0.

## 7. Relation to public indices

[Artificial Analysis Intelligence Index](https://artificialanalysis.ai/methodology/intelligence-benchmarking) v5.1.1, read on 29 December 2026, for the full-precision models:

| Model | Index |
|---|---:|
| [Mistral 5 Nano](https://artificialanalysis.ai/models/mistral-5-0-nano) | 34 |
| [Muse Glimmer 1.5 (xhigh)](https://artificialanalysis.ai/models/muse-glimmer-1-5) | 31 |
| [Qwen4 35B A3B (xhigh)](https://artificialanalysis.ai/models/qwen4-35b-a3b) | 24 |

The index is built from nine evaluations, most of them agentic or tool-based. Strata IQ Test runs no agents and tests quantised models with a limited output budget. The two numbers measure different things; only the ordering of models may be compared, with caution.

## 8. Limitations

- Small test: 78 tasks, 10 of them code.
- The generated families are narrow; a model can be strong or weak at one puzzle type without that saying much about others.
- The difficulty levels are not yet calibrated on real models.
- Code, honesty and instruction tasks are fixed and public in the repository; future models may have seen them.
- The honesty part measures only the behaviour on explicit questions with an `UNKNOWN` option given.
- Quantisation and engine are part of the result: it describes a model **as installed**, not the original model.
- The score depends on the chosen category weights.
- A run is long: on the reference PC about 32 min (Qwen4 35B) and 159 min (Mistral 5 Nano).
- A request is limited to 3600 s. On slow models a long reply can exceed it and counts as a server error.

## 9. Verification

Before release the answer keys of the generated tasks of 13 seeds were recomputed from the task text by an independent solver written in Python, with no difference. The reference solutions of the ten code tasks pass their hidden tests. The complete procedure of version 2.0.0 was run in PowerShell 7.4.6 against a mock server. Version 2.1.0 was then run with real models on the reference PC (section 6.1). The grading change of 2.1.1 was checked in PowerShell 7.4.6 on the seven saved `cpu6502` replies of those runs.

## 10. Version history

| Version | Change |
|---|---|
| 2.1.1 | the `[SENT]` line says what will be published; `cpu6502` accepts "MOS Technology, Inc." and a trailing remark in parentheses |
| 2.1.0 | optional publishing of full runs with default settings |
| 2.0.0 | generated tasks with a difficulty ladder, 78 tasks, weighted score 0–100, new code and honesty tasks |
| 1.0.1 | code with `from __future__` no longer fails; the report shows answers to instruction tasks |
| 1.0.0 | first version |

## References

1. S. K. Park, K. W. Miller, *Random number generators: good ones are hard to find*, Communications of the ACM 31(10), 1988.
2. R. Smullyan, *What Is the Name of This Book?*, 1978.
3. G. Rote, *Crossing the bridge at night*, Bulletin of the EATCS 78, 2002.
4. [Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html).
5. [Artificial Analysis — Intelligence benchmarking methodology](https://artificialanalysis.ai/methodology/intelligence-benchmarking).

## See also

- [Strata Performance Run](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_EN.md)

---
*Author: Marcin Grygiel / FirstEverTech*  
*Document date: 1 January 2027*
