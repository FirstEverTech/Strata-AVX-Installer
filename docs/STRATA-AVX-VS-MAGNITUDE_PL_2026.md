<p align="left">
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_EN_2026.md">🇬🇧 English</a> |
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md">🇵🇱 Polski</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=de&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md">🇩🇪 Deutsch</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=fr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md">🇫🇷 Français</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=es&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md">🇪🇸 Español</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=pt&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md">🇧🇷 Português</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=nl&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md">🇳🇱 Nederlands</a>
  <br>
  <a href="https://translate.google.com/translate?sl=pl&tl=zh-CN&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md">🇨🇳 中文</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=ja&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md">🇯🇵 日本語</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=ko&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md">🇰🇷 한국어</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=it&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md">🇮🇹 Italiano</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=tr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md">🇹🇷 Türkçe</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=ar&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md">🇸🇦 العربية</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=hi&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md">🇮🇳 हिन्दी</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=ru&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA-AVX-VS-MAGNITUDE_PL_2026.md">🇷🇺 Русский</a>
</p>

# Strata AVX vs Magnitude: bezpośrednie porównanie na identycznym sprzęcie

**TL;DR: Na tej samej maszynie (Xeon E5-1680 v2, tylko AVX, 4,38 GHz + RTX 4070 Ti 12 GB + 32 GB DDR3) i tym samym pliku GGUF (Qwen4-35B-A3B, UD-IQ4_XS) ten sam benchmark (v1.2.1, tryb quick, prompt 8K, okno kontekstu 128K) daje Stracie 0.2.33 prędkość dekodowania 122,2 t/s i prefillu 3867,3 t/s, wobec 33,7 t/s i 1781,0 t/s dla Magnitude 0.3.36 (3,63× i 2,17×). W trzech promptach w czacie na żywo (po jednym przebiegu) stosunek prędkości dekodowania na token wyniósł 3,53×, 1,71× i 2,00×. Przy krótkim powitaniu („Hi!”) faza rozumowania widoczna w interfejsie czatu trwała 0,3 s na Stracie wobec 5,2 s na Magnitude. Całkowite czasy dla dłuższych promptów różnią się bardziej niż prędkość dekodowania (~7× i ~5,9×), głównie dlatego, że Magnitude wygenerował 2,4–4,1× więcej tokenów. Jeden system, cztery przebiegi benchmarku na rozmiar, jeden przebieg na prompt na żywo: wszystkie liczby traktuj orientacyjnie.**

---

## Po co powstało to porównanie

17 grudnia 2026 na trackerze upstream Straty pojawiła się dyskusja. Jeden z użytkowników zwrócił uwagę, że Magnitude nie wymaga żadnej kompilacji i „po prostu działa”. To uczciwy i ważny argument — wygoda ma znaczenie.

Dlatego zainstalowałem Magnitude 0.3.36 na tej samej maszynie, na której już działa Strata AVX Installer, wczytałem ten sam plik GGUF i uruchomiłem ten sam benchmark na obu silnikach oraz trzy prompty generacji na żywo.

To pomiar na jednym systemie, a nie kontrolowane badanie laboratoryjne. Jego celem jest podanie właścicielom systemów tylko z AVX konkretnych liczb wraz z listą tego, co zostało i czego nie zostało zapisane (patrz [Ograniczenia](#ograniczenia--czego-nie-zapisano)).

---

## Platforma testowa

| Komponent | Specyfikacja |
|---|---|
| CPU | Intel Xeon E5-1680 v2 (Ivy Bridge-EP, 2013), podkręcony do 4375 MHz, **tylko AVX** (bez AVX2). Raport benchmarku drukuje napis Intela „@ 3.00GHz” (zegar bazowy) |
| Płyta główna | ASUS P9X79 Pro (Intel X79, PCIe 3.0) |
| GPU | ASUS TUF Gaming GeForce RTX 4070 Ti 12 GB GDDR6X OC, podkręcony (+160 / +1850 MHz); według benchmarku: 12282 MB, sterownik 621.47, compute capability 8.9 |
| RAM | 32 GB DDR3, 4 moduły, quad-channel, 2333 MHz CL10-11-11-28 CR2 (zestaw Corsair Vengeance DDR3-2400). Raport benchmarku drukuje 1866 MHz, co jest błędnym odczytem Windows |
| System | Windows 11 |
| Model | Qwen4-35B-A3B GGUF, kwantyzacja **UD-IQ4_XS** (ten sam plik dla obu silników) |
| Benchmark | `strata_benchmark.py` v1.2.1, tryb `quick` (prompty 1K i 8K, po 4 przebiegi: 2 zimne + 2 ciepłe), okno kontekstu 131072 tokenów (128K), prędkości z zegara silnika |
| Testy na żywo | 3 prompty, po 1 przebiegu, 17 grudnia 2026 |
| Silniki | Strata 0.2.33 (zbudowana przez Strata AVX Installer 2026.12.0001) vs Magnitude 0.3.36 (wersja dystrybucyjna) |

Binarny plik Straty skompilowano z `STRATA_ISA_FLOOR=avx` i wsparciem NVIDIA CUDA (CUDA Toolkit 13.5). Magnitude użyto w wersji dystrybucyjnej, bez dodatkowych kroków kompilacji. W obu przebiegach z 17 grudnia użyto sterownika 621.47.

---

## Wyniki syntetycznego benchmarku (prompt 8K, okno kontekstu 128K)

Oba silniki zmierzono tym samym benchmarkiem: `strata_benchmark.py` v1.2.1, tryb `quick` (prompty 1K i 8K, po 4 przebiegi: 2 zimne + 2 ciepłe), okno kontekstu 131072 tokenów (128K). Prędkości pochodzą z zegara silnika (decode = wygenerowane tokeny ÷ czas dekodowania silnika). Do liczb nagłówkowych użyto linii *Score* z narzędzia. Po sprawdzeniu z liniami poszczególnych przebiegów jest to mediana czterech przebiegów dla dekodowania i średnia z dwóch zimnych przebiegów dla prefillu (ciepłe przebiegi trafiają w cache promptu, więc ich prefill nie jest miarodajny).

| Prompt 8K, *Score* | Strata 0.2.33 (AVX) | Magnitude 0.3.36 | Stosunek |
|---|---:|---:|---:|
| **Prędkość dekodowania** | **122,2 t/s** | 33,7 t/s | **3,63×** |
| **Prędkość prefillu** | **3867,3 t/s** | 1781,0 t/s | **2,17×** |

| Prompt 1K, *Score* | Strata 0.2.33 (AVX) | Magnitude 0.3.36 | Stosunek |
|---|---:|---:|---:|
| Prędkość dekodowania | 123,6 t/s | 32,7 t/s | 3,78× |
| Prędkość prefillu | 1852,5 t/s | 749,5 t/s | 2,47× |

Linia *Best* narzędzia (najlepszy pojedynczy przebieg, prompt 8K) daje dekodowanie 123,5 vs 41,1 t/s (3,00×) i prefill 3872,3 vs 2141,0 t/s (1,81×).

Wartości poszczególnych przebiegów, prompt 8K (tak jak drukuje narzędzie):

| Przebieg | Decode Strata | Prefill Strata | Decode Magnitude | Prefill Magnitude |
|---|---:|---:|---:|---:|
| cold 1 | 114,4 t/s | 3872,3 t/s | 30,9 t/s | 1420,9 t/s |
| cold 2 | 123,5 t/s | 3862,3 t/s | 27,3 t/s | 2141,0 t/s |
| warm 1 | 122,2 t/s | n/d (prompt w cache) | 36,5 t/s | n/d (prompt w cache) |
| warm 2 | 122,3 t/s | n/d (prompt w cache) | 41,1 t/s | n/d (prompt w cache) |

Dwa zimne przebiegi prefillu Straty różnią się o 0,3%; Magnitude o 1,5× (1420,9 vs 2141,0 t/s). Dekodowanie wahało się w zakresie 114,4–123,5 t/s na Stracie i 27,3–41,1 t/s na Magnitude. Przebiegi wykonano 17 grudnia 2026 o 03:23:35 UTC (Strata) i 13:28:13 UTC (Magnitude).

| Wynik benchmarku Strata 0.2.33 | Wynik benchmarku Magnitude 0.3.36 |
|:---:|:---:|
| ![Wynik benchmarku Strata](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/Benchmark_Strata_20261217.png) | ![Wynik benchmarku Magnitude](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/Benchmark_Magnitude_20261217.png) |

![Benchmark Head-to-Head](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/News_Benchmark.jpg)

Pełne wyniki w formie machine-readable oraz kolejne zgłoszenia społeczności znajdują się w [issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1).

---

## Testy na żywo (opóźnienie, przepustowość, czas całkowity)

Trzy prompty uruchomiono po jednym razie na każdym silniku: krótkie powitanie („Hi!”), kompletny skrypt Pythona skanujący katalogi (tylko biblioteka standardowa) oraz weekendowy plan migracji Win10→Win11 + M365 (tabela Markdown). Wszystkie poniższe wartości pochodzą z opublikowanych logów ([Strata](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/TEST_STRATA_LOG.md), [Magnitude](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/TEST_MAGNITUDE_LOG.md)), chyba że oznaczono je jako *wyliczone*. *(Osobny zapis porównania promptów obok siebie przepadł podczas restartu komputera przed zarchiwizowaniem; ta sekcja opiera się wyłącznie na zachowanych logach.)*

**Faza rozumowania (czas „Thought” pokazywany przez interfejs czatu):**

| Prompt | Strata 0.2.33 | Magnitude 0.3.36 |
|---|---:|---:|
| Proste powitanie („Hi!”) | **0,3 s** | **5,2 s** |
| Skrypt Pythona skanujący katalogi | 1,6 s | 109,3 s |
| Plan migracji (tabela Markdown) | 0,8 s | 39,1 s |

**Długość odpowiedzi, prędkość dekodowania i czas całkowity:**

| Prompt | Metryka | Strata 0.2.33 | Magnitude 0.3.36 | Stosunek |
|---|---|---:|---:|---:|
| „Hi!” | Tokeny wyjściowe | 48 | 118 | 2,5× |
| „Hi!” | Prędkość dekodowania | 70,6 t/s | 20 t/s | 3,53× |
| „Hi!” | Czas całkowity | ≈0,7 s *(wyliczone)* | 8,3 s (TTFT 2,4 s) | — |
| Skrypt | Tokeny wyjściowe | 1 461 | 5 945 | 4,07× |
| Skrypt | Prędkość dekodowania | 63,2 t/s | 37 t/s | 1,71× |
| Skrypt | Czas całkowity | ≈23 s *(wyliczone)* | 163,2 s (TTFT 1,5 s) | ≈7,1× |
| Plan migracji | Tokeny wyjściowe | 1 020 | 2 482 | 2,43× |
| Plan migracji | Prędkość dekodowania | 77,9 t/s | 39 t/s | 2,00× |
| Plan migracji | Czas całkowity | ≈13 s *(wyliczone)* | 76,9 s (TTFT 12,5 s) | ≈5,9× |

*Wyliczone* = tokeny wyjściowe ÷ prędkość dekodowania. Log Straty zawiera tylko liczbę tokenów i tok/s; nie ma w nim czasu całkowitego ani TTFT, więc TTFT nie da się porównać między silnikami. Liczby tokenów podano tak, jak raportuje je każda aplikacja.

**Jak czytać te liczby:**

- Porównaniem silników „jabłka do jabłek” jest prędkość dekodowania na token: 3,53×, 1,71× i 2,00×. Na dwóch długich generacjach wynosi ona 1,7–2,0×.
- Większe stosunki czasów całkowitych (≈7,1× i ≈5,9×) łączą prędkość dekodowania z inną ilością wygenerowanego tekstu. Przy identycznych wagach Magnitude wygenerował 2,4–4,1× więcej tokenów i znacznie dłużej przebywał w fazie rozumowania. Logi nie pokazują dlaczego (prompt systemowy, szablon czatu i ustawienia próbkowania obu interfejsów nie były porównywane).
- Dla planu migracji log Magnitude pokazuje prefill 6 073 tokenów z prędkością 488 t/s przy 271 tokenach w cache, co odpowiada TTFT 12,5 s.
- Prędkość dekodowania Straty na żywo (63,2–77,9 t/s) jest wyraźnie niższa niż jej wynik w benchmarku (122,2 t/s); przyczyny nie zbadano. Prędkość dekodowania Magnitude na długich promptach (37–39 t/s) jest zgodna z jej ciepłymi przebiegami benchmarku (36,5 i 41,1 t/s) i wyższa niż w przebiegach zimnych (30,9 i 27,3 t/s).

### Pełne zapisy rozmów z testów na żywo i zrzuty ekranu

Kompletne zapisy testów na żywo (prompty, bloki rozumowania / *Thought*, odpowiedzi i metryki dla każdego promptu) są opublikowane w repozytorium, aby każdy mógł sprawdzić każdy przebieg. Jedyną zmianą jest usunięcie jednego zbłąkanego znacznika `[cite: N]` na końcu każdego pliku.

| Strata AVX (0.2.33) | Magnitude (0.3.36) |
|:---:|:---:|
| ![Zrzut ekranu z testu na żywo Strata 0.2.33](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/Test_Strata.png) | ![Zrzut ekranu z testu na żywo Magnitude 0.3.36](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/Test_Magnitide.png) |
| **Log z czatu:** [TEST_STRATA_LOG.md](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/TEST_STRATA_LOG.md) | **Log z czatu:** [TEST_MAGNITUDE_LOG.md](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/TEST_MAGNITUDE_LOG.md) |

### Jakość odpowiedzi

Jakości odpowiedzi nie oceniano punktowo. Co sprawdzono:

- **Skrypt Pythona:** oba skrypty uruchomiono później na tym samym drzewie katalogów i wypisały identyczne sumy (51 880 plików, 1 254,05 MB). W tym teście oba są funkcjonalnie poprawne. Skrypt Magnitude jest bardziej rozbudowany (opcje argparse, ograniczony kopiec na największe pliki, rozmiar na rozszerzenie); skrypt Straty jest prostszy.
- **Plan migracji:** oba silniki wygenerowały plan czterofazowy z trzema zadaniami, czasem trwania, ryzykiem i mitygacją w każdej fazie. W odpowiedzi Straty występuje jeden zbłąkany token CJK („迁移”) wewnątrz angielskiego zdania; w odpowiedzi Magnitude nie ma takiego tokenu.

Wniosek dla tych trzech promptów: nie zaobserwowano różnicy jakości, która zmieniałaby praktyczny efekt, ale jeden przebieg na prompt nie wystarcza, aby wykazać równą jakość ani wykluczyć wpływu kompilacji AVX.

---

## Skalowanie kontekstu (tylko Strata)

Zmierzone osobno 15 grudnia 2026 przy użyciu `strata_benchmark.py` 1.0.3 (tryb `quick`, prompt 8K, 4 przebiegi na rozmiar), Strata **0.2.31**, engine 0.1.80, installer 2026.12.0001, sterownik NVIDIA 621.47, Windows 11. Okno kontekstu zmieniano w menu tray między przebiegami. Dekodowanie utrzymuje się na poziomie 82–95% wartości dla 64K do 512K, po czym spada gwałtownie:

| Okno kontekstu | Decode t/s | Decode vs 64K | Prefill t/s | Prefill vs 64K |
|---:|---:|---:|---:|---:|
| 64K | 124,8 | 100% | 3 633 | 100% |
| 128K | 118,2 | 95% | 3 820 | 105% |
| 192K | 115,8 | 93% | 3 689 | 102% |
| 256K | 110,7 | 89% | 3 069 | 84% |
| 384K | 102,2 | 82% | 2 337 | 64% |
| 512K | 106,7 | 85% | 1 846 | 51% |
| 640K | 77,8 | 62% | 1 506 | 41% |
| 768K | 67,2 | 54% | 1 415 | 39% |
| 896K | 49,3 | 40% | 1 110 | 31% |
| 1M | 38,8 | 31% | 983 | 27% |

> Wiersz 128K (prompt 8K, okno 128K) i nagłówkowy benchmark powyżej używają tych samych ustawień promptu i okna, ale pochodzą z różnych wersji Straty, różnych wersji skryptu benchmarku i z różnych dni (0.2.31 / 1.0.3 z 15 grudnia vs 0.2.33 / 1.2.1 z 17 grudnia). Różnice wynoszą −3,3% dla dekodowania (118,2 vs 122,2 t/s) i −1,2% dla prefillu (3 820 vs 3867,3 t/s). Nie można ich przypisać wyłącznie zmienności między przebiegami.
>
> Zużycia RAM podczas przebiegów skalowania nie zapisano, więc przyczyna spadku powyżej 512K nie jest ustalona; swapowanie na systemie z 32 GB jest jednym z kandydatów.

![Skalowanie kontekstu](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/Context%20Scaling.png)

---

## Ograniczenia / czego nie zapisano

- Jeden system, jeden plik modelu, cztery przebiegi benchmarku na rozmiar (2 zimne + 2 ciepłe), jeden przebieg na prompt na żywo. Rozrzut między przebiegami widać w kolumnach min–max, ale nie oszacowano go inaczej.
- Konfiguracja offloadu obu silników (warstwy / eksperci na GPU vs CPU), typ KV cache, flash attention, liczba wątków, rozmiary batchy.
- Ustawienia próbkowania i rozumowania (thinking) obu interfejsów; prompty systemowe obu interfejsów.
- Raport benchmarku Magnitude nie wykrył kwantyzacji („quant -”) i identyfikuje model jako `local:qwen4-35b-a3b-iq4_xs:177c4638b254`. Oba silniki wczytały ten sam plik GGUF (potwierdzone przez autora); sam raport nie zawiera hasha pliku.
- Zużycie RAM podczas przebiegów skalowania kontekstu.
- Backend Magnitude nie jest nazwany w interfejsie aplikacji, więc porównanie dotyczy „Straty (dostrojonej pod AVX) versus Magnitude w wersji dystrybucyjnej”, a nie hipotetycznej Magnitude skompilowanej pod AVX.

---

## Co oznaczają te liczby w praktyce

* **Wygoda** – wygrywa Magnitude. Pobierz, zainstaluj, uruchom. Bez Visual Studio, bez CUDA Toolkit, bez kompilacji.
* **Prędkość na token na tym systemie tylko z AVX** – Strata była szybsza w każdym pomiarze: 3,63× (syntetyczny benchmark dekodowania) i 1,7–3,5× (prędkość dekodowania na żywo).
* **Czas do gotowej odpowiedzi** – na dwóch długich promptach Strata skończyła w ≈1/7 i ≈1/6 czasu Magnitude. Około 1,7–2× z tego wynika z prędkości dekodowania; reszta z tego, że Magnitude wygenerował więcej tokenów, i z jego dłuższej fazy rozumowania.
* **Krótkie odpowiedzi** – przy „Hi!” faza rozumowania trwała 0,3 s na Stracie wobec 5,2 s na Magnitude (całkowity czas Magnitude to 8,3 s, w tym TTFT 2,4 s).
* **Jakość odpowiedzi** – w trzech promptach nie zaobserwowano praktycznej różnicy (patrz [Jakość odpowiedzi](#jakość-odpowiedzi)); to nie jest ocena punktowa.

---

## Podsumowanie

Jeśli Twoim priorytetem jest najniższy próg wejścia, żeby uruchomić lokalny model 35B, Magnitude jest prostym punktem startu.

Jeśli Twoim priorytetem jest liczba tokenów na sekundę na sprzęcie, który ma tylko AVX (dokładnie dlatego powstał Strata AVX Installer), to na tym systemie Xeon E5-1680 v2 + RTX 4070 Ti Strata 0.2.33 dekodowała 3,63× szybciej w benchmarku syntetycznym (122,2 vs 33,7 t/s) i 1,7–3,5× szybciej w czacie na żywo, z 2,17× wyższą prędkością prefillu w benchmarku. Wyniki pochodzą z jednego systemu z ograniczeniami wymienionymi powyżej, a zgłoszenia społeczności w [issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1) pozwalają je potwierdzić lub podważyć.

Oba narzędzia mają swoje miejsce. Wybierz w zależności od tego, czy bardziej cenisz szybki start bez kompilacji, czy stałą prędkość wnioskowania.

---

*Autor: Marcin Grygiel aka FirstEver ([LinkedIn](https://www.linkedin.com/in/marcin-grygiel))*  
*Daty testów: 17 grudnia 2026 (benchmark i testy na żywo), 15 grudnia 2026 (skalowanie kontekstu)*  
*Pełny log benchmarku: [FirstEverTech/Strata-AVX-Installer#1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1)*
*Korekty, 18 grudnia 2026: stosunek prefillu poprawiony z 1,81× na 2,17× (wcześniejsza liczba porównywała wynik Straty z najlepszym pojedynczym przebiegiem Magnitude); dekodowanie Straty poprawione z 122,3 na 122,2 t/s zgodnie z wydrukiem narzędzia; czasy dla „Hi!” ujednolicono do wartości fazy rozumowania z logów; oba silniki zmierzono tym samym benchmarkiem v1.2.1.*
