# Texts to post

Two texts: **A** is the full protocol (post as a pinned issue in `Strata-AVX-Installer`; results are collected there). **B** is a short, neutral note for the upstream Strata repository (post as a Discussion, not an issue). Items in `<angle brackets>` must be filled in before posting.

---

## A. Issue in FirstEverTech/Strata-AVX-Installer

**Title:** Test protocol: does AVX2 matter for local LLM inference? (+ quick regression check between Strata versions)

### Why

There is no published, reproducible comparison of an AVX-floor Strata build against an AVX2 build on the same CPU. Claims in both directions ("AVX2 is faster", "AVX2 downclocks the CPU and is slower") are currently untested for local LLM inference. This issue defines a short protocol so results from different machines are comparable. Hypotheses, stated in advance:

- **H0:** no difference between the AVX and the AVX2 build.
- **H1:** the AVX2 build is faster.
- **H2:** the AVX build is faster (for example because heavy AVX2 load lowers CPU clocks).

### Who can help

Anyone with a CPU that has **AVX2** (any recent Intel or AMD) and an NVIDIA GPU. About 1–2 hours, mostly waiting for downloads.

### Part 1: AVX build vs AVX2 build

Both builds must come from the **same Strata release** and report the **same engine version**.

1. Install **Strata AVX Installer** (it builds the engine with `STRATA_ISA_FLOOR=avx`). On an AVX2 CPU it warns that the official app can run the model directly; continue anyway. Pin the Strata release with `<installer parameter or step that selects a release>`.
2. Install the **official Strata release with the same version number** from `https://github.com/Niko1221/Strata/releases`.
3. Use the **same GGUF file** in both. Compare `Get-FileHash <file> -Algorithm SHA256` for both copies; the hashes must be identical.
4. Set the **same context window** in both (for comparability with existing results: 131072 tokens) and the same GPU offload setting. Write down the offload value; it is passed to the script below.
5. Start the model in one build at a time (never both at once). The benchmark expects an OpenAI-compatible server at `127.0.0.1:<port>` exposing `/v1/models`, `/props` and `/v1/chat/completions`. Default port is 8080; pass `--port` if the build uses another one. For the official app: `<how to start the model with the local API enabled and which port it uses>`.
6. Run the benchmark (standard library only, Python 3):

   ```
   python strata_benchmark.py --mode quick --no-publish --gpu-layers <value> --engine-version "<strata version>-avx"
   ```

   and for the official build:

   ```
   python strata_benchmark.py --mode quick --no-publish --gpu-layers <value> --engine-version "<strata version>-official"
   ```

   Use the script version `<tag or commit>` for every run. Each result records `script_sha256`, so different script versions can be told apart. `--mode quick` runs 1K and 8K prompts, 2 cold + 2 warm runs each; decode speed is measured over 96 generated tokens from the engine's own timings.
7. Repeat **A, B, A, B** (at least 3 sessions per build), with a few minutes' pause between runs, the same Windows power plan, no other heavy applications, and the same GPU driver throughout.
8. Check that the `Engine:` line in `report.md` shows the same Strata and engine version for both builds. If it does not, the pair is not valid.

### Report (paste into a comment)

- CPU model, core count, RAM size / speed / channels, GPU, driver version, Windows version, power plan
- Strata version and engine version (`Engine:` line) for each build
- SHA-256 of the GGUF file, context window, `--gpu-layers` value
- The full `report.md` of every run (the `results.json` is optional)
- Optional but valuable for H2: CPU clock and package power during the run (for example a HWiNFO sensor log), at least for one A run and one B run

### How results will be read

Per machine, the median 8K decode and 8K prefill of the AVX build are compared with the AVX2 build. A difference counts only if it is larger than the spread between runs of the same build (the min–max columns in the report). On the author's AVX-only system, single 8K decode runs spread from 114.4 to 123.5 t/s (Strata 0.2.33), so small differences are expected to be noise.

### Known limitation of Part 1

Official release vs installer build differs not only in ISA: the installer compiles locally for the detected CUDA architecture with its own CMake options (`STRATA_NATIVE_EXPERTS=ON`, `STRATA_Q6K_EXPERTS=ON`, `STRATA_GEOMETRY=q4_lite`). The official package's build options are not documented here. Part 1 therefore answers a practical question ("which package is faster on my PC"), not a pure ISA question.

### Part 2 (clean test, optional)

Compile the same Strata commit twice with identical CMake options, changing only `STRATA_ISA_FLOOR` (`avx` vs `<value for AVX2, to be confirmed from upstream CMake>`). Run the Part 1 benchmark on both. This isolates the instruction-set effect.

### Part 3: quick regression check between Strata versions

For people who report "it got slower after an update":

1. Keep model, context window, GPU driver and `--gpu-layers` constant.
2. For each Strata version to compare, run `python strata_benchmark.py --mode quick --gpu-layers <value>` **three times** (about 12 seconds per run on an RTX 4070 Ti system).
3. Every run appends a line to `benchmark-results\history.csv` (date, Strata version, engine version, 8K decode and prefill, context window, GPU layers). To list them:

   ```
   Import-Csv "C:\AI\Strata-data\files\benchmark-results\history.csv" | Sort-Object date | Format-Table date, strata, engine_version, decode_tps_8k, prefill_tps_8k, context_window -AutoSize
   ```

4. Compare the median of the three runs per version. Post the table in this issue together with the CPU, GPU, driver and model SHA-256.

A regression is only reported if the difference between versions exceeds the spread between the three runs of one version.

---

## B. Short note for the upstream Strata repository (Discussion)

**Title:** Community benchmark: AVX vs AVX2 builds and speed across Strata versions

Hi, I maintain Strata AVX Installer, which builds the engine with `STRATA_ISA_FLOOR=avx` for CPUs without AVX2. I would like to collect data to answer two questions on real hardware:

1. On a CPU **with** AVX2, is there a measurable difference between an AVX-floor build and an AVX2 build of the same Strata release? I do not have an AVX2 system to test this myself, and I do not assume either result.
2. Does speed change between Strata versions on the same machine? Several threads mention slowdowns after updates, and there is no common measurement for them.

The protocol (same release and engine version, same GGUF SHA-256, same context window, a stdlib-only benchmark script that reads the engine's own timings, 3 repeated runs per configuration) is here: `<link to issue A>`. Results are collected in `<link to results issue>`. If anything in the protocol misrepresents how upstream Strata works (ports, API endpoints, build options), please correct me and I will update it.
