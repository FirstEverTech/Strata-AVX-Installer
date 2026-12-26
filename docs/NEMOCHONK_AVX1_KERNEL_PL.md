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

# Kernel AVX1 dla NemoChonk — z 3,9 do 27,9 t/s na CPU bez AVX2

**Plik źródłowy:** `ncx_cpu_expert_iq_avx1.cpp` (wbudowany w `strata-avx-installer.ps1`)  
**Instalator:** 2026.12.0006 · **Strata:** 0.2.44 (silnik 0.1.96) · **Benchmark:** 1.4.1  
**Data:** 26 grudnia 2026  
**Implementacja:** Claude (Anthropic)  
**Projekt:** [FirstEverTech/Strata-AVX-Installer](https://github.com/FirstEverTech/Strata-AVX-Installer)  
**Wynik:** [Issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1)

## Cel

NemoChonk (Mistral 5) działa na osobnym silniku Straty, `ncx`. Eksperci, których nie ma w VRAM, są liczeni na CPU. Na CPU z AVX, ale bez AVX2, i-quanty GGUF **nie miały kernela wektorowego**: każdy taki ekspert przechodził przez pętlę skalarną. Ten dokument zapisuje, jak powstał brakujący kernel, aby można było użyć tej metody ponownie.

## Problem

Log silnika pokazywał, że wybrana została ścieżka AVX1:

```text
[ncx] CPU experts: 8 threads (avx1), misses of decode steps are computed in place from RAM
```

Ta etykieta była myląca. W Stracie 0.2.42 i 0.2.44 kernele AVX1 (`ncx_cpu_expert_avx1.inc`) obejmują tylko MXFP4, S2_E8P i S3_K. Dla kodów GGUF IQ funkcja `rows_dot_avx1` przechodziła do `rows_dot_scalar`, która wywołuje `iq_dot_sb_host` po jednym superbloku. Kernele IQ istniały tylko w `ncx_cpu_expert_iq_avx2.cpp` i `ncx_cpu_expert_iq_avx512.cpp`.

Punktem wyjścia nie była więc optymalizacja istniejącego kernela, lecz jego brak.

## Metoda

Kernel AVX2 potraktowano jako specyfikację i przetłumaczono na AVX1. Arytmetyka się nie zmieniła.

| AVX2 | AVX1 |
|---|---|
| 256-bitowe operacje całkowite (`__m256i`) | dwie połówki 128-bitowe (`struct vi`) |
| FMA (`_mm256_fmadd_ps`) | mnożenie, potem dodawanie |
| F16C half → float | skalarne `half_to_float` (F16C niewymagane) |
| permutacja linii po `packs` w kwantyzatorze | kwantyzator napisany od nowa na 128-bitowych `packs`, w naturalnej kolejności |

Tłumaczenie wykonał skrypt konwertujący (mechaniczna zamiana intrinsics, ręcznie napisane zamienniki kwantyzatora i kilku konstrukcji 256-bitowych), dzięki czemu logika dekodowania jest identyczna z oryginałem. 256-bitowe operacje zmiennoprzecinkowe zostały, bo AVX1 je ma.

```cpp
struct vi { __m128i lo, hi; };
inline vi v_sign8(vi a, vi b) { return {_mm_sign_epi8(a.lo, b.lo), _mm_sign_epi8(a.hi, b.hi)}; }
inline vi v_maddubs(vi a, vi b) { return {_mm_maddubs_epi16(a.lo, b.lo), _mm_maddubs_epi16(a.hi, b.hi)}; }
inline vi v_madd16(vi a, vi b) { return {_mm_madd_epi16(a.lo, b.lo), _mm_madd_epi16(a.hi, b.hi)}; }
inline __m256 v_cvt_ps(vi a) { return _mm256_cvtepi32_ps(_mm256_insertf128_si256(_mm256_castsi128_si256(a.lo), a.hi, 1)); }
inline __m256 v_fmadd(__m256 a, __m256 b, __m256 c) { return _mm256_add_ps(_mm256_mul_ps(a, b), c); }
```

## Jak liczy kernel

1. **Aktywacje** są kwantyzowane do int8 raz na wywołanie, w blokach po 256 wartości z jedną skalą na blok (`amax / 127`). Maski zapisują, które 32-elementowe fragmenty są niezerowe.
2. **Wagi IQ2_XXS** to superbloki po 66 bajtów na 256 wag: 16-bitowa skala i 8 fragmentów po 8 bajtów. Fragment zawiera cztery indeksy siatki (po 8 modułów), cztery 7-bitowe pola znaków (parzystość) i 4-bitową skalę fragmentu.
3. **Każdy fragment** jest dekodowany raz, a potem stosowany do wszystkich tokenów paczki przez `sign`, `maddubs`, `madd`, `add`. Sumy całkowite są dokładne.
4. **Fragmenty zerowe** są pomijane. Po `relu²` wiele aktywacji drugiej macierzy jest zerami.

Dekoder:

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

Pętla wewnętrzna:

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

Ten sam plik obsługuje IQ1_S, IQ1_M, IQ2_XS, IQ2_S, IQ3_XXS, IQ3_S, IQ4_XS, Q4_K i Q8_0.

## Integracja

Cztery miejsca w `engine/src/nemochonk`:

| Plik | Zmiana |
|---|---|
| `ncx/ncx_cpu_expert_iq_avx1.cpp` | nowy plik |
| `ncx/ncx_cpu_expert_impl.hpp` | dwie deklaracje |
| `ncx/ncx_cpu_expert_avx1.inc` | przekierowanie w `rows_dot_avx1` i `rows_dot_m_avx1` |
| `CMakeLists.txt` | nowe źródło, kompilowane z `/arch:AVX` |

Przekierowanie (jeden token):

```cpp
    if (code >= DC_IQ1_S && code <= DC_Q8_0 && (K & 255) == 0 && K <= 32 * 256) {
        rows_dot_iq_avx1(code, base, K, r0, nrows, x, out);
        return;
    }
```

Kompilacja:

```cmake
target_sources(ncx_cpuexp PRIVATE ncx/ncx_cpu_expert_iq_avx1.cpp)
if(MSVC)
  set_source_files_properties(ncx/ncx_cpu_expert_iq_avx1.cpp PROPERTIES COMPILE_OPTIONS "/arch:AVX")
else()
  set_source_files_properties(ncx/ncx_cpu_expert_iq_avx1.cpp PROPERTIES COMPILE_OPTIONS "-mavx")
endif()
```

Instalator sam nakłada te zmiany (`Add-NemoAvx1Kernel`) na sklonowane źródła:

- Nie zmienia niczego, jeśli każdej oczekiwanej linii nie znajdzie dokładnie raz. Wtedy kompiluje bez kernela i wypisuje ostrzeżenie.
- `nemochonk-build.json` zapisuje `avx1iq`, więc istniejący silnik przebudowuje się jeden raz.

## Weryfikacja

Przed wydaniem instalatora kernel porównano ze ścieżką skalarną i z kernelem AVX2 na maszynie z AVX2 (Linux, g++, plik AVX1 kompilowany z `-mavx -mno-avx2 -mno-fma -mno-f16c`). Danymi były losowe bloki i losowe aktywacje, gęste i rzadkie, od 1 do 9 tokenów, 768 i 4096 kolumn.

| Format | AVX1 vs skalar (wzgl. L2, maks.) | AVX1 vs AVX2 (wzgl. L2, maks.) |
|---|---|---|
| IQ1_S | 1,2e-2 | 2,8e-7 |
| IQ1_M | 1,4e-2 | 3,4e-7 |
| IQ2_XXS | 9,9e-3 | 1,7e-7 |
| IQ2_XS | 9,9e-3 | 1,6e-7 |
| IQ2_S | 1,0e-2 | 1,4e-7 |
| IQ3_XXS | 1,1e-2 | 1,6e-7 |
| IQ3_S | 1,1e-2 | 1,7e-7 |
| IQ4_XS | 1,2e-2 | 1,5e-7 |
| Q4_K | 2,1e-2 | 1,8e-7 |
| Q8_0 | 9,5e-3 | 2,5e-7 |

- Różnica względem ścieżki skalarnej wynika z aktywacji int8: ścieżka skalarna używa float. AVX2 kwantyzuje tak samo.
- Dla IQ1_S oryginalny dyspozytor AVX2 używa ścieżki skalarnej, więc porównanie zrobiono z funkcją kernela AVX2 wywołaną bezpośrednio.
- Jeden cały ekspert IQ2_XXS na jednym wątku: skalar ok. 19–24 ms, AVX1 0,57–1,22 ms (17–36×). Pomiar na maszynie testowej, nie na komputerze referencyjnym.

Funkcję nakładającą zmiany uruchomiono na źródłach 0.2.42 i 0.2.44, z końcami linii LF i CRLF, za każdym razem dwukrotnie.

## Wynik

Komputer referencyjny: Xeon E5-1680 v2 (8 rdzeni, AVX), RTX 4070 Ti 12 GB, 32 GB RAM, Windows 11, sterownik 621.47, kontekst 128K. Model: `NemoChonk-Nano-95B-A7B-Preview-GSQ-RCO-IQ2_XXS`. Oba przebiegi: Strata 0.2.44, benchmark 1.4.1, tryb `quick`, 26 grudnia 2026.

| Benchmark | Skalar (00:45 UTC) | Kernel AVX1 (11:32 UTC) | Zmiana |
|---|---|---|---|
| Decode 1k | 4,0 t/s | 30,9 t/s | 7,7× |
| Decode 8k | 3,9 t/s | 27,9 t/s | 7,2× |
| Prefill 1k | 1273,6 t/s | 1316,2 t/s | +3% |
| Prefill 8k | 1634,0 t/s | 1768,2 t/s | +8% |
| Czas benchmarku | 207 s | 42 s | 4,9× krócej |

Cały model zyskuje mniej niż pojedynczy ekspert, bo krok dekodowania to nie tylko eksperci na CPU. Tego podziału nie profilowano.

| Oficjalny kernel (skalarny / rezerwowy) | Kernel AVX1 (niniejszy wkład) |
| --- | --- |
| ![Official kernel](https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/refs/heads/main/assets/Mintral_Official_Kernel.png) | ![AVX1 kernel](https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/refs/heads/main/assets/Mintral_AVX1_Kernel.png) |

## Jak użyć metody ponownie

1. Sprawdź, którą ścieżkę ISA wybiera silnik, a potem które formaty ta ścieżka **naprawdę** implementuje. Sama etykieta w logu nie wystarcza.
2. Znajdź kernel wyższej ISA dla tego samego formatu. Traktuj go jak specyfikację.
3. Tłumacz bez zmiany arytmetyki. Ścieżkę skalarną zostaw nietkniętą jako punkt odniesienia.
4. Przed kompilacją silnika testuj na losowych danych względem obu.
5. Zmieniaj źródła tylko wtedy, gdy są w nich oczekiwane linie.
6. Porównaj cały model tym samym benchmarkiem przed i po.

Do testu A/B zmienna środowiskowa `NCX_CPU_ISA=scalar` wymusza ścieżkę skalarną dla całej puli ekspertów CPU.

## Interpretacja i ograniczenia

- **Zakres.** NemoChonk i jego silnik `ncx`. Silnik Qwen4 w Stracie 0.2.44 ma już kernele AVX1 i nie zyskuje na tym pliku.
- **Jeden komputer, po jednym przebiegu.** Benchmark `quick` przed i po; liczby nie są ogólną miarą dla innych CPU.
- **Jakość.** Porównanie numeryczne dotyczyło pojedynczych wierszy. Jakości odpowiedzi modelu nie oceniano.
- **Upstream.** Nowsza Strata może zmienić modyfikowane linie albo dodać własny kernel; wtedy instalator pomija poprawkę.

## Zobacz także

- [Strata Performance Run](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_PL.md)
- [Local LLM Benchmark 1.4.1](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md)
- [Strata AVX Installer](https://github.com/FirstEverTech/Strata-AVX-Installer)
- [Strata](https://github.com/Niko1221/Strata) — silnik źródłowy (MIT)

---

*Autor: Marcin Grygiel / FirstEverTech*  
*Data dokumentu: 26 grudnia 2026*
