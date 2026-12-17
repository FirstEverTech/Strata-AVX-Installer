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

**TL;DR: Na dokładnie tym samym Xeonie E5-1680 v2 z 2013 r. (AVX @ 4,38 GHz) + RTX 4070 Ti + 32 GB DDR3 i tych samych wagach Qwen4-35B-A3B (UD-IQ4_XS) Strata 0.2.33 osiąga 122,3 t/s dekodowania i 3867,3 t/s prefillu przy prompcie 8K (okno kontekstu 128K). Magnitude 0.3.36 osiąga 33,7 t/s dekodowania i 2141,0 t/s prefillu. Oznacza to 3,63× szybsze dekodowanie i 1,81× szybszy prefill na korzyść Straty. W czacie na żywo proste „Hi!” zajęło ~0,6 s na Stracie i ~5,3 s na Magnitude, przy porównywalnej jakości odpowiedzi obu silników.**

---

## Po co powstało to porównanie

17 grudnia 2026 na trackerze upstream Straty pojawiła się dyskusja. Jeden z użytkowników zwrócił uwagę, że Magnitude nie wymaga żadnej kompilacji i „po prostu działa”. To uczciwy i ważny argument — wygoda ma znaczenie.

Dlatego zainstalowałem Magnitude 0.3.36 na tej samej maszynie, na której już działa Strata AVX Installer, wczytałem identyczny plik modelu i uruchomiłem zarówno wbudowany benchmark, jak i testy generacji na żywo.

To nie jest materiał marketingowy. To kontrolowany pomiar na jednej konkretnej konfiguracji sprzętowej, żeby właściciele systemów tylko z AVX mogli podjąć świadomą decyzję.

---

## Platforma testowa

| Komponent | Specyfikacja |
|---|---|
| CPU | Intel Xeon E5-1680 v2 (Ivy Bridge-EP, 2013), podkręcony do 4,38 GHz, **tylko AVX** (bez AVX2) |
| GPU | NVIDIA GeForce RTX 4070 Ti 12 GB |
| RAM | 32 GB DDR3-2333 (quad-channel) |
| Model | Qwen4-35B-A3B GGUF, kwantyzacja **UD-IQ4_XS** |
| Kontekst i benchmark | Okno kontekstu 128K; test benchmarkowy 8K oraz testy na żywo |
| Silniki | Strata 0.2.33 (zbudowana przez Strata AVX Installer 2026.12.0001) vs Magnitude 0.3.36 (app) |

Binarny plik Straty skompilowano z `STRATA_ISA_FLOOR=avx` i pełnym wsparciem NVIDIA CUDA. Magnitude użyto w wersji dystrybucyjnej — zero dodatkowych kroków kompilacji.

---

## Wyniki syntetycznego benchmarku (prompt 8K, kontekst 128K)

| Metryka | Strata 0.2.33 (AVX) | Magnitude 0.3.36 | Stosunek |
|---|---:|---:|---:|
| **Prędkość dekodowania** | **122,3 t/s** | 33,7 t/s | **3,63×** |
| **Prędkość prefillu** | **3867,3 t/s** | 2141,0 t/s | **1,81×** |

![Benchmark Head-to-Head](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/News_Benchmark.jpg)

Pełne wyniki w formie machine-readable oraz kolejne zgłoszenia społeczności znajdują się w [issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1).

---

## Opóźnienie na żywo, przepustowość i jakość odpowiedzi

Testy na żywo przeprowadzono na obu silnikach w identycznych warunkach sprzętowych i na tym samym modelu — zaczynając od krótkiego powitania („Hi!”), a następnie sprawdzając dłuższe i bardziej złożone prompty. *(Uwaga: osobny zapis szczegółowego porównania promptów przepadł podczas restartu komputera przed zapisaniem historii, więc poniższe zestawienie opiera się na zachowanych pomiarach i obserwacjach z testów na żywo.)*

| Prompt / Test | Strata (czas rzeczywisty) | Magnitude (czas rzeczywisty) | Uwagi o jakości i szybkości |
|---|---:|---:|---|
| Proste powitanie („Hi!”) | ~0,3 s | ~5,2 s | Krótka odpowiedź; na Magnitude wyraźnie dominuje opóźnienie / TTFT |
| Kompletny skrypt Pythona skanujący katalogi (tylko stdlib) | ~23 s (1 461 tokenów @ ~63 t/s) | ~163 s (5 945 tokenów @ ~37 t/s) | Oba silniki wygenerowały poprawny, użyteczny kod; Strata zakończyła ~7× szybciej |
| Weekendowy plan migracji Win10→Win11 + M365 (tabela Markdown) | ~13 s (1 020 tokenów @ ~78 t/s) | ~77 s (2 482 tokenów @ ~39 t/s) | Strukturalne wyjście; obie tabele były spójne i użyteczne |

Przybliżona przepustowość słów obserwowana w czacie na żywo:

| Silnik | Słowa angielskie/s | Słowa polskie/s |
|---|---:|---:|
| Strata 0.2.33 | ~92–95 | ~49–61 |
| Magnitude 0.3.36 | ~25–26 | ~13–17 |

### Pełne zapisy rozmów z testów na żywo i zrzuty ekranu

Dla pełnej przejrzystości kompletne, nieedytowane zapisy rozmów z testów na żywo (wraz z promptami, blokami wewnętrznego rozumowania / *Thought*, odpowiedziami oraz metrykami wydajności dla każdego promptu) zostały opublikowane w repozytorium, aby każdy mógł je samodzielnie przeanalizować i zweryfikować:

| Strata AVX (0.2.33) | Magnitude (0.3.36) |
|:---:|:---:|
| ![Zrzut ekranu z testu na żywo Strata 0.2.33](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/Test_Strata.png) | ![Zrzut ekranu z testu na żywo Magnitude 0.3.36](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/Test_Magnitide.png) |
| **Log z czatu:** [TEST_STRATA_LOG.md](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/TEST_STRATA_LOG.md) | **Log z czatu:** [TEST_MAGNITUDE_LOG.md](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/TEST_MAGNITUDE_LOG.md) |

### Jakość wypowiedzi i odniesienie do modeli chmurowych (~120 t/s)

- **Jakość wypowiedzi:** Ponieważ oba środowiska korzystają z tych samych wag `Qwen4-35B-A3B` (`UD-IQ4_XS`), **jakość odpowiedzi była porównywalna i wysoka** na obu silnikach — kompilacja pod AVX w Stracie nie obniża jakości samych odpowiedzi. Główna różnica w codziennej pracy dotyczy responsywności i czasu oczekiwania na wynik, a nie „mądrości” modelu.
- **Porównanie z popularnymi modelami chmurowymi (~120 t/s):** Przyjmując ~120 t/s jako obecną średnią prędkość generacji popularnych modeli chmurowych, Strata 0.2.33 (~122,3 t/s dekodowania przy 8K) pozwala osiągnąć zbliżone tempo lokalnie na zestawie AVX + RTX 4070 Ti, podczas gdy Magnitude 0.3.36 (33,7 t/s) działa na tym samym sprzęcie około czterokrotnie wolniej.

---

## Skalowanie kontekstu (tylko Strata)

Strata pozostaje użyteczna daleko poza punktem testowym 8K. Na tym samym sprzęcie krzywa dekodowania utrzymuje się względnie płasko do ~512K, po czym pojawia się wyraźniejszy spadek (prawdopodobnie związany z presją na pamięć przy 32 GB RAM):

| Kontekst | Decode t/s | Prefill t/s |
|---:|---:|---:|
| 64K | 125 | 3633 |
| 128K | 118 | 3820 |
| 256K | 111 | 3069 |
| 512K | 107 | 1846 |
| 640K | 78 | 1506 |
| 1M | 39 | 983 |

> Uwaga: pomiary skalowania kontekstu i benchmark z sekcji wyżej powstały w osobnych przebiegach. Niewielkie różnice przy tej samej wielkości kontekstu (np. prefill dla 128K: 3867,3 vs 3820 t/s) mieszczą się w granicach zmienności pomiarów między kolejnymi przebiegami (<2%).

![Skalowanie kontekstu](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/assets/Context%20Scaling.png)

---

## Co oznaczają te liczby w praktyce

- **Wygoda** – wygrywa Magnitude. Pobierz, zainstaluj, uruchom. Bez Visual Studio, bez CUDA Toolkit, bez kompilacji.
- **Surowa przepustowość na sprzęcie tylko z AVX** – wygrywa Strata z dużą przewagą, gdy silnik jest skompilowany specjalnie pod AVX + CUDA, osiągając w testach poziom zgodny z obecną średnią ~120 t/s popularnych modeli chmurowych.
- **Odczucie interaktywne** – różnica 3–4× w prędkości dekodowania jest natychmiast zauważalna w czacie. Czekanie ~5,3 s na proste powitanie versus ~0,6 s wyraźnie zmienia komfort pracy.
- **Jakość odpowiedzi** – porównywalna na obu silnikach przy tych samych wagach modelu; wybór zależy przede wszystkim od pożądanej szybkości i wygody wdrożenia.
- **Uwaga o sprawiedliwości** – backend Magnitudy nie jest nazwany w interfejsie aplikacji. Porównanie dotyczy więc „Straty (dostrojonej pod AVX) versus Magnitude w wersji dystrybucyjnej”, a nie hipotetycznej Magnitudy skompilowanej pod AVX.

---

## Podsumowanie

Jeśli Twoim priorytetem jest najniższy próg wejścia, żeby szybko uruchomić lokalny model 35B bez konfiguracji środowiska — Magnitude jest prostym punktem startu.

Jeśli Twoim priorytetem jest maksymalna liczba tokenów na sekundę na sprzęcie, który ma tylko AVX (dokładnie dlatego powstał Strata AVX Installer), liczby są jednoznaczne: na tej 13-letniej platformie Xeon + RTX 4070 Ti Strata zapewnia 3,63× wyższą prędkość dekodowania (122,3 vs 33,7 t/s — w okolicach obecnej średniej ~120 t/s modeli chmurowych) i 1,81× wyższą prędkość prefillu przy zachowaniu porównywalnej jakości odpowiedzi.

Oba narzędzia mają swoje miejsce. Wybierz w zależności od tego, czy bardziej cenisz szybki start bez kompilacji, czy stałą prędkość wnioskowania.

---

*Autor: Marcin Grygiel aka FirstEver ([LinkedIn](https://www.linkedin.com/in/marcin-grygiel))*  
*Data testu: 17 grudnia 2026*  
*Pełny log benchmarku: [FirstEverTech/Strata-AVX-Installer#1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1)*
