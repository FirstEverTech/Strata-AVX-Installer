<p align="left">
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_EN.md">🇬🇧 English</a> |
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_PL.md">🇵🇱 Polski</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=de&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_EN.md">🇩🇪 Deutsch</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=fr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_EN.md">🇫🇷 Français</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=es&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_EN.md">🇪🇸 Español</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=pt&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_EN.md">🇧🇷 Português</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=nl&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_EN.md">🇳🇱 Nederlands</a> |
  <br>
  <a href="https://translate.google.com/translate?sl=en&tl=zh-CN&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_EN.md">🇨🇳 中文</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ja&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_EN.md">🇯🇵 日本語</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ko&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_EN.md">🇰🇷 한국어</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=it&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_EN.md">🇮🇹 Italiano</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=tr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_EN.md">🇹🇷 Türkçe</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ar&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_EN.md">🇸🇦 العربية</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=hi&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_EN.md">🇮🇳 हिन्दी</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ru&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/NEMOCHONK_AVX1_KERNEL_EN.md">🇷🇺 Русский</a>
</p>

# NemoChonk AVX1 kernel — from 3.9 to 27.9 t/s on a CPU without AVX2

**Source file:** `ncx_cpu_expert_iq_avx1.cpp` (embedded in `strata-avx-installer.ps1`)  
**Installer:** 2026.12.0006 · **Strata:** 0.2.44 (engine 0.1.96) · **Benchmark:** 1.4.1  
**Date:** 26 December 2026  
**Implementation:** Claude (Anthropic)  
**Project:** [FirstEverTech/Strata-AVX-Installer](https://github.com/FirstEverTech/Strata-AVX-Installer)  
**Result:** [Issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1)

## Purpose

NemoChonk (Mistral 5) runs on Strata's separate `ncx` engine. Experts that are not in VRAM are computed on the CPU. On a CPU with AVX but without AVX2 the GGUF i-quants had **no vector kernel**: every such expert went through a scalar loop. This document records how the missing kernel was made, so that the method can be used again.

## The problem

The engine log showed that the AVX1 path was selected:

```text
[ncx] CPU experts: 8 threads (avx1), misses of decode steps are computed in place from RAM
```

The label was misleading. In Strata 0.2.42 and 0.2.44 the AVX1 kernels (`ncx_cpu_expert_avx1.inc`) cover MXFP4, S2_E8P and S3_K only. For the GGUF IQ codes `rows_dot_avx1` fell through to `rows_dot_scalar`, which calls `iq_dot_sb_host` one superblock at a time. IQ kernels existed only in `ncx_cpu_expert_iq_avx2.cpp` and `ncx_cpu_expert_iq_avx512.cpp`.

So the starting point was not an optimisation of an existing kernel but a missing one.

## Method

The AVX2 kernel was taken as the specification and translated to AVX1. The arithmetic was not changed.

| AVX2 | AVX1 |
|---|---|
| 256-bit integer operations (`__m256i`) | two 128-bit halves (`struct vi`) |
| FMA (`_mm256_fmadd_ps`) | multiply, then add |
| F16C half → float | scalar `half_to_float` (no F16C requirement) |
| lane permute after `packs` in the quantiser | quantiser rewritten with 128-bit `packs`, natural order |

The translation was done by a conversion script (mechanical renaming of the intrinsics, hand-written replacements for the quantiser and the few 256-bit constructs), which keeps the decoding logic identical to upstream. 256-bit float operations stay, because AVX1 has them.

```cpp
struct vi { __m128i lo, hi; };
inline vi v_sign8(vi a, vi b) { return {_mm_sign_epi8(a.lo, b.lo), _mm_sign_epi8(a.hi, b.hi)}; }
inline vi v_maddubs(vi a, vi b) { return {_mm_maddubs_epi16(a.lo, b.lo), _mm_maddubs_epi16(a.hi, b.hi)}; }
inline vi v_madd16(vi a, vi b) { return {_mm_madd_epi16(a.lo, b.lo), _mm_madd_epi16(a.hi, b.hi)}; }
inline __m256 v_cvt_ps(vi a) { return _mm256_cvtepi32_ps(_mm256_insertf128_si256(_mm256_castsi128_si256(a.lo), a.hi, 1)); }
inline __m256 v_fmadd(__m256 a, __m256 b, __m256 c) { return _mm256_add_ps(_mm256_mul_ps(a, b), c); }
```

## How the kernel computes

1. **Activations** are quantised to int8 once per call, in blocks of 256 values with one scale per block (`amax / 127`). Masks record which 32-value chunks are non-zero.
2. **IQ2_XXS weights** come in superblocks of 66 bytes for 256 weights: a 16-bit scale, then 8 chunks of 8 bytes. One chunk holds four grid indices (8 magnitudes each), four 7-bit sign fields (even parity) and a 4-bit chunk scale.
3. **One chunk** is decoded once and then applied to every token of the batch with `sign`, `maddubs`, `madd`, `add`. All integer sums are exact.
4. **Zero chunks** are skipped. After `relu²` many activations of the second matrix are zero.

Decoder:

```cpp
template <> struct IqDec32Avx1<DC_IQ2_XXS> {
    static constexpr int SBB = 66;
    static constexpr float K = 0.125f;
    static inline void decode(const uint8_t* sb, int ib, vi& g, vi& sgn, vi& sc) {
        const uint8_t* q = sb + 2 + ib * 8;
        const uint32_t w0 = iq_u32(q), w1 = iq_u32(q + 4);
        g = v_set_64(static_cast<long long>(iqtab::iq2xxs_grid[w0 >> 24]),
                       static_cast<long long>(iqtab::iq2xxs_grid[(w0 >> 16) & 255]),
                       static_cast<long long>(iqtab::iq2xxs_grid[(w0 >> 8) & 255]),
                       static_cast<long long>(iqtab::iq2xxs_grid[w0 & 255]));
        sgn = v_set_64(static_cast<long long>(kEvenSignsIq.vec[(w1 >> 21) & 127]),
                       static_cast<long long>(kEvenSignsIq.vec[(w1 >> 14) & 127]),
                       static_cast<long long>(kEvenSignsIq.vec[(w1 >> 7) & 127]),
                       static_cast<long long>(kEvenSignsIq.vec[w1 & 127]));
        sc = v_loadu((kScaleVecsIq.s32[w1 >> 28]));
    }
};
```

Inner loop:

```cpp
for (int ib = 0; ib < 8; ++ib) {
    const uint8_t bit = static_cast<uint8_t>(1u << ib);
    if (!(any_nz & bit)) continue;
    vi g, sgn, sc;
    Dec::decode(sb, ib, g, sgn, sc);
    for (int m = 0; m < M; ++m) {
        if (!(qx[m][s].nz32 & bit)) continue;
        const vi xv = v_load((qx[m][s].qs + ib * 32));
        const vi xs = v_sign8(xv, sgn);
        const vi p16 = v_maddubs(g, xs);
        acci[m] = v_add32(acci[m], v_madd16(p16, sc));
    }
}
```

The same file covers IQ1_S, IQ1_M, IQ2_XS, IQ2_S, IQ3_XXS, IQ3_S, IQ4_XS, Q4_K and Q8_0.

## Integration

Four places in `engine/src/nemochonk`:

| File | Change |
|---|---|
| `ncx/ncx_cpu_expert_iq_avx1.cpp` | new file |
| `ncx/ncx_cpu_expert_impl.hpp` | two declarations |
| `ncx/ncx_cpu_expert_avx1.inc` | dispatch in `rows_dot_avx1` and `rows_dot_m_avx1` |
| `CMakeLists.txt` | new source, compiled with `/arch:AVX` |

Dispatch (single token):

```cpp
    if (code >= DC_IQ1_S && code <= DC_Q8_0 && (K & 255) == 0 && K <= 32 * 256) {
        rows_dot_iq_avx1(code, base, K, r0, nrows, x, out);
        return;
    }
```

Build:

```cmake
target_sources(ncx_cpuexp PRIVATE ncx/ncx_cpu_expert_iq_avx1.cpp)
if(MSVC)
  set_source_files_properties(ncx/ncx_cpu_expert_iq_avx1.cpp PROPERTIES COMPILE_OPTIONS "/arch:AVX")
else()
  set_source_files_properties(ncx/ncx_cpu_expert_iq_avx1.cpp PROPERTIES COMPILE_OPTIONS "-mavx")
endif()
```

The installer applies this itself (`Add-NemoAvx1Kernel`) to the cloned sources:

- It changes nothing unless every expected line is found exactly once. Otherwise it builds without the kernel and prints a warning.
- `nemochonk-build.json` records `avx1iq`, so an existing engine is rebuilt once.

## Verification

Before the installer was released, the kernel was compared with the scalar path and with the AVX2 kernel on a machine with AVX2 (Linux, g++, the AVX1 file compiled with `-mavx -mno-avx2 -mno-fma -mno-f16c`). Inputs were random blocks and random activations, dense and sparse, 1 to 9 tokens, 768 and 4096 columns.

| Format | AVX1 vs scalar (rel. L2, max) | AVX1 vs AVX2 (rel. L2, max) |
|---|---|---|
| IQ1_S | 1.2e-2 | 2.8e-7 |
| IQ1_M | 1.4e-2 | 3.4e-7 |
| IQ2_XXS | 9.9e-3 | 1.7e-7 |
| IQ2_XS | 9.9e-3 | 1.6e-7 |
| IQ2_S | 1.0e-2 | 1.4e-7 |
| IQ3_XXS | 1.1e-2 | 1.6e-7 |
| IQ3_S | 1.1e-2 | 1.7e-7 |
| IQ4_XS | 1.2e-2 | 1.5e-7 |
| Q4_K | 2.1e-2 | 1.8e-7 |
| Q8_0 | 9.5e-3 | 2.5e-7 |

- The difference from the scalar path comes from the int8 activations: the scalar path uses float. The AVX2 path quantises the same way.
- For IQ1_S the upstream AVX2 dispatcher uses the scalar path, so the comparison was made against the AVX2 kernel function called directly.
- One whole IQ2_XXS expert on one thread: scalar about 19–24 ms, AVX1 0.57–1.22 ms (17–36×). Measured on the test machine, not on the reference PC.

The patching function was run on the 0.2.42 and 0.2.44 sources, with LF and CRLF line endings, twice each.

## Result

Reference PC: Xeon E5-1680 v2 (8 cores, AVX), RTX 4070 Ti 12 GB, 32 GB RAM, Windows 11, driver 621.47, context 128K. Model: `NemoChonk-Nano-95B-A7B-Preview-GSQ-RCO-IQ2_XXS`. Both runs: Strata 0.2.44, benchmark 1.4.1, mode `quick`, 26 December 2026.

| Benchmark | Scalar (00:45 UTC) | AVX1 kernel (11:32 UTC) | Change |
|---|---|---|---|
| Decode 1k | 4.0 t/s | 30.9 t/s | 7.7× |
| Decode 8k | 3.9 t/s | 27.9 t/s | 7.2× |
| Prefill 1k | 1273.6 t/s | 1316.2 t/s | +3% |
| Prefill 8k | 1634.0 t/s | 1768.2 t/s | +8% |
| Benchmark time | 207 s | 42 s | 4.9× shorter |

The whole model gains less than one expert does, because a decode step is more than the CPU experts. The split was not profiled.

| Official kernel (scalar / fallback) | AVX1 kernel (this contribution) |
| --- | --- |
| ![Official kernel](https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/refs/heads/main/assets/Mintral_Official_Kernel.png) | ![AVX1 kernel](https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/refs/heads/main/assets/Mintral_AVX1_Kernel.png) |

## Using the method again

1. Read which ISA path the engine selects, then check which formats that path **really** implements. The log label is not enough.
2. Find the kernel of the next higher ISA for the same format. Use it as the specification.
3. Translate without changing the arithmetic. Keep the scalar path untouched as the reference.
4. Test on random data against both, before building the engine.
5. Patch the sources only when the expected lines are present.
6. Compare the whole model with the same benchmark before and after.

For an A/B test the environment variable `NCX_CPU_ISA=scalar` forces the scalar path for the whole CPU expert pool.

## Interpretation and limitations

- **Scope.** NemoChonk and its `ncx` engine. The Qwen4 engine of Strata 0.2.44 already has AVX1 kernels and does not gain from this file.
- **One PC, one run each.** A `quick` benchmark before and after; the numbers are not a general figure for other CPUs.
- **Quality.** The numerical comparison was made per row. The quality of model answers was not evaluated.
- **Upstream.** A newer Strata may change the patched lines or bring its own kernel; the installer then skips the patch.

## See also

- [Strata Performance Run](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_EN.md)
- [Local LLM Benchmark 1.4.1](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md)
- [Strata AVX Installer](https://github.com/FirstEverTech/Strata-AVX-Installer)
- [Strata](https://github.com/Niko1221/Strata) — the upstream engine (MIT)

---

*Author: Marcin Grygiel / FirstEverTech*  
*Document date: 26 December 2026*
