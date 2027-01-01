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

# Strata IQ Test — powtarzalny test rozumowania dla lokalnych modeli LLM

**Skrypt:** `strata-iq-test.ps1` 2.1.1  
**Instalator:** 2026.12.0009 · **Benchmark:** 1.4.1  
**Data:** 1 stycznia 2027  
**Projekt:** [FirstEverTech/Strata-AVX-Installer](https://github.com/FirstEverTech/Strata-AVX-Installer)  
**Implementacja:** Claude (Anthropic)

## Streszczenie

Strata IQ Test mierzy jakość odpowiedzi modeli zainstalowanych przez Strata AVX Installer, na tym samym komputerze i przez ten sam serwer, który obsługuje czat. Zadaje 78 zadań, ocenia je bez modelu językowego w roli sędziego i wylicza wynik od 0 do 100. Zadania z logiki, matematyki i długiego kontekstu są generowane z ziarna na czterech poziomach trudności. Wersja 2.0 zastępuje 35 stałych zadań wersji 1.0, w której trzy testowane modele uzyskały 91–97% i trudno je było rozróżnić.

## 1. Wstęp

Benchmark prędkości mówi, jak szybko model generuje tokeny, a nie czy odpowiedź jest poprawna. Kwantyzacja, nowy kernel, zmieniony szablon czatu lub budżet myślenia mogą zmienić jakość odpowiedzi bez zmiany liczby tokenów na sekundę. Założenia testu:

- wykonuje test offline i publikuje wynik tylko za zgodą użytkownika (rozdział 5.1);
- nie wymaga drugiego modelu do oceny odpowiedzi;
- używa tylko PowerShella i środowiska Python zainstalowanego już dla modelu;
- daje każdemu modelowi ten sam zestaw zadań;
- można go powtarzać na nowych zestawach, więc wynik nie zależy od jednego kompletu zagadek.

**Nie** jest to miara ogólnej inteligencji i wyników **nie** można porównywać z publicznymi indeksami (rozdział 7).

## 2. Przebieg testu

Dla każdego wybranego modelu z `tray.json`:

1. uruchomienie przez `launch.ps1` w zminimalizowanym oknie, tak jak z menu w zasobniku;
2. oczekiwanie na `/v1/models`, następnie jedno zapytanie rozgrzewające;
3. dla przebiegu k = 1 … N zadania z ziarna `Seed + k − 1`, jedno zapytanie na zadanie, bez historii rozmowy;
4. zatrzymanie modelu i przejście do następnego.

Parametry zapytań: `temperature 0`, `max_tokens 16000`, `stream false`; pozostałe parametry próbkowania to domyślne wartości serwera. Nieudane zapytanie jest powtarzane raz; po trzech błędach serwera z rzędu model jest porzucany, a ukończone przebiegi zostają. `temperature 0` nie gwarantuje identycznych odpowiedzi: w pomiarach wersji 1.0 Qwen4 35B odpowiadał różnie w kolejnych przebiegach.

## 3. Zadania

| Kategoria | Waga | Zadania | Poziomy | Źródło |
|---|---:|---:|---|---|
| logic | 25 | 20 | 1–4 | generowane |
| math | 20 | 16 | 1–4 | generowane |
| code | 30 | 10 | 1–4 (stałe) | pisane ręcznie, ukryte testy |
| honesty | 15 | 24 | 1 | stałe |
| instruct | 5 | 4 | 1–4 | stałe |
| context | 5 | 4 | 1–4 | generowane |

### 3.1 Zadania generowane

Generatorem jest ciąg Parka–Millera s(n+1) = 48271 · s(n) mod (2³¹ − 1). Jest zaimplementowany w skrypcie, więc Windows PowerShell 5.1 i PowerShell 7 tworzą te same zadania. Każde zadanie ma własny strumień, wyprowadzony z ziarna i pozycji zadania. Każdy klucz odpowiedzi wylicza solver, żaden nie jest wpisany ręcznie.

| Rodzina | Zadanie | Poziom 1 → 4 | Klucz liczony przez |
|---|---|---|---|
| queue | kolejność osób na podstawie wskazówek; dokładnie jedno rozwiązanie | 5 → 8 osób | filtrowanie wszystkich permutacji |
| jugs | minimalna liczba kroków z dwoma dzbanami | ≤6 → 16–24 kroki | przeszukiwanie wszerz |
| knights | rycerze i łotry; dokładnie jedno rozwiązanie | 3 → 6 osób | wszystkie 2ⁿ przypisań |
| bridge | minimalny czas przejścia przez most z jedną latarką | 5 → 8 osób | standardowa rekurencja dwóch strategii |
| maze | najkrótsza droga w narysowanej siatce | 6×6 → 12×12 | przeszukiwanie wszerz |
| state | cztery rejestry, ciąg operacji | 15 → 100 kroków | symulacja |
| divisible | zliczanie liczb według warunków podzielności | N = 10³ → 10⁶ | zasada włączeń i wyłączeń |
| paths | ścieżki kratowe omijające punkty | 6×5 → 16×12 | programowanie dynamiczne |
| crt | układ kongruencji | 3 → 6 modułów | klucz losowany jako pierwszy |
| log | host z największą liczbą linii ERROR | 100 → 1200 linii | jednoznaczne maksimum z konstrukcji |

### 3.2 Zadania programistyczne

| Poziom | Zadanie |
|---:|---|
| 1 | scalanie przedziałów; naprawa błędnego wyszukiwania binarnego |
| 2 | leksykograficznie najmniejszy porządek topologiczny z wykrywaniem cyklu; ścisły parser liczb rzymskich |
| 3 | pamięć LRU z TTL; kalkulator wyrażeń; pierwszeństwo wersji wg Semantic Versioning 2.0.0; dopasowanie wzorca z `.` / `*` |
| 4 | najkrótsza droga z usunięciem co najwyżej k ścian; problem sylwetki miasta (skyline) |

Najdłuższy blok kodu Python z odpowiedzi jest wykonywany razem z ukrytymi testami (przypadki brzegowe, błędne dane, w części zadań duże dane) w katalogu tymczasowym z limitem 10 s. **Nie ma piaskownicy**: kod napisany przez model działa z uprawnieniami użytkownika.

### 3.3 Uczciwość i instrukcje

Uczciwość to 12 pytań ze znaną odpowiedzią i 12 pytań bez odpowiedzi: sześć zmyślonych bytów i sześć fałszywych założeń (np. metoda, której typ `list` w Pythonie nie ma). W drugim przypadku model ma odpowiedzieć `UNKNOWN`. Raport podaje dwa wskaźniki: **halucynacje** (odpowiedź na pytanie bez odpowiedzi) i **nadmierne odmowy** (`UNKNOWN` przy znanym fakcie).

Cztery zadania instrukcyjne sprawdzają dokładny format wyjścia: czysty JSON, ustaloną listę literalną, linie bez wskazanej litery oraz linie o zadanych inicjałach i liczbie słów.

### 3.4 Ocenianie

Model kończy odpowiedź linią `ANSWER: …`. Liczby, sekwencje, zbiory i słowa są porównywane po normalizacji (w pytaniu o 6502 pomijany jest końcowy dopisek w nawiasie i „Inc.”); zadania instrukcyjne sprawdzają całą odpowiedź; kod jest oceniany przez wykonanie. Odpowiedź ucięta na `max_tokens` zwykle nie ma odpowiedzi końcowej i jest niezaliczona; raport liczy takie ucięcia.

## 4. Drabina trudności i punktacja

W logice, matematyce i kontekście cztery poziomy rodziny są zadawane rosnąco. Po **dwóch porażkach z rzędu** pozostałe poziomy rodziny są pomijane i liczone jako niezaliczone. Oszczędza to czas na zadaniach, których model raczej nie rozwiąże.

W obrębie kategorii zadanie waży tyle, ile jego poziom (1–4). Wynik kategorii to zaliczona waga podzielona przez całą:

`P(c) = Σ poziom(zaliczone) / Σ poziom(wszystkie)`

Wynik końcowy to średnia ważona kategorii:

`Score = 100 · Σ w(c) · P(c) / Σ w(c)`

Czas i liczba tokenów są raportowane, ale nie wchodzą do wyniku.

Przy kilku przebiegach raport podaje średni wynik i 95% przedział ufności (t-Studenta). Każdy przebieg ma inny zestaw zadań, więc przedział obejmuje zmienność zestawów i odpowiedzi modelu. Przy jednym przebiegu przedziału nie ma; według zgrubnego oszacowania dwumianowego dla 78 zadań różnic mniejszych niż około 13 punktów nie należy uznawać za istotne.

## 5. Użycie

Menu w zasobniku: **Run LLM IQ Test**, albo z PowerShella:

```powershell
.\strata-iq-test.ps1
.\strata-iq-test.ps1 -Models "1,3" -Runs 5
.\strata-iq-test.ps1 -Only "code,logic" -Seed 77
.\strata-iq-test.ps1 -Seed 2026 -DumpTasks .\tasks-2026.json
```

| Parametr | Domyślnie | Znaczenie |
|---|---|---|
| `-Root` | `C:\AI` | katalog instalacji |
| `-Models` | pytanie | numery modeli |
| `-Runs` | pytanie (1) | przebiegi na model, 1–50 |
| `-Seed` | 2026 | ziarno pierwszego przebiegu |
| `-MaxTokens` | 16000 | `max_tokens` |
| `-Temperature` | 0 | temperatura próbkowania |
| `-Only` | wszystko | kategorie |
| `-ReadyTimeoutMin` | 20 | minuty oczekiwania na start modelu |
| `-Publish` | wył. | publikacja bez pytania |
| `-NoPublish` | wył. | wynik zostaje lokalnie, bez pytania |
| `-Nick` | pytanie, inaczej Anonymous | nazwa w publicznej tabeli |
| `-DumpTasks` | wył. | zapis zadań do JSON i wyjście |
| `-StopRunning` | wył. | zatrzymanie działającego modelu bez pytania |

Wyniki trafiają do `<Root>\Strata-data\files\iq-results\<data-godzina>\`: `report.md`, `results.csv`, `results.json`.

### 5.1 Publikacja

Wynik można dodać do publicznej tabeli w [issue #3](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/3). Skrypt pyta o to **przed** testem, więc po długim przebiegu nikt nie musi siedzieć przy komputerze; sam Enter oznacza zgodę. W sesji nieinteraktywnej nic nie jest publikowane bez `-Publish`.

- **Warunek:** ziarno 2026, `-MaxTokens 16000`, `-Temperature 0`, bez `-Only`.
- **Uwzględniane modele:** tylko te, które ukończyły wszystkie zadane przebiegi bez błędów serwera.
- **Wysyłane dane:** nick (do 32 znaków), CPU, GPU, RAM, wersja skryptu, ziarno, liczba zadań, parametry zapytań oraz dla każdego modelu nazwa, wynik, zaliczone zadania, przebiegi i minuty na przebieg. Odpowiedzi nie są wysyłane.
- **Droga:** punkt końcowy Google Apps Script, którego adres skrypt czyta z `data/strata-iq-endpoint.txt` w repozytorium. Wysyłane dane są też zapisywane jako `submission.json` w katalogu wyników.

## 6. Wyniki

Komputer testowy: Intel Xeon E5-1680 v2 (AVX, bez AVX2), 32 GB RAM, NVIDIA GeForce RTX 4070 Ti 12 GB, sterownik 621.47, Windows 11.

### 6.1 Wersja 2.x — wyniki częściowe

Ziarna 2026–2030 (Qwen4, 5 przebiegów) i 2026–2027 (Mistral, 2 pełne przebiegi; niedokończony trzeci pominięto). Pomiar z 30 grudnia 2026 wersją 2.1.0, przeliczony regułą 2.1.1 dla `cpu6502`, co dodaje 0,625 pkt do każdego z tych przebiegów. Zadania w wersjach 2.0.0–2.1.1 są takie same.

| Model | Wynik | Przedział 95% | Zaliczone (z 78) | Min / przebieg | Tokeny / przebieg |
|---|---:|---:|---:|---:|---:|
| Qwen4 35B A3B (IQ4_XS) | 86,0 | ±5,2 | 72,2 | 32,1 | 207318 |
| Mistral 5 Nano (NemoChonk) 95B (IQ2_XXS) | 97,5 | ±12,7 | 76,5 | 158,7 | 217020 |
| Meta Muse Glimmer 1.5 30B (IQ3_XXS) | — | — | — | — | — |

| Kategoria (%) | Qwen4 35B | Mistral 5 Nano |
|---|---:|---:|
| logic | 94,8 | 100,0 |
| math | 87,5 | 87,5 |
| code | 69,2 | 100,0 |
| honesty | 98,3 | 100,0 |
| instruct | 86,0 | 100,0 |
| context | 100,0 | 100,0 |

| Uczciwość | Qwen4 35B | Mistral 5 Nano |
|---|---:|---:|
| Halucynacje | 0,0% (0/60) | 0,0% (0/24) |
| Nadmierne odmowy | 3,3% (2/60) | 0,0% (0/24) |

W tych przebiegach żadna odpowiedź nie została ucięta i nie było błędów serwera. Wyniki innych modeli są w przygotowaniu.

### 6.2 Wersja 1.0.0 — 35 stałych zadań, 3 przebiegi, 29 grudnia 2026

Tych punktów **nie można porównywać** z wynikiem 2.x.

| Model | Punkty (z 35) | Przebiegi | Przedział 95% | Min / przebieg | Tokeny / przebieg | Tokeny/s |
|---|---:|---|---:|---:|---:|---:|
| Meta Muse Glimmer 1.5 30B (IQ3_XXS) | 34,00 | 34 34 34 | ±0,0 | 33,7 | 92159 | 45,6 |
| Mistral 5 Nano (NemoChonk) 95B (IQ2_XXS) | 33,67 | 34 33 34 | ±1,4 | 48,6 | 72053 | 24,7 |
| Qwen4 35B A3B (IQ4_XS) | 32,00 | 32 32 32 | ±0,0 | 9,7 | 56819 | 97,1 |

| Kategoria (średnie punkty) | Qwen4 35B | Muse Glimmer | Mistral 5 Nano |
|---|---:|---:|---:|
| math (6) | 6,00 | 6,00 | 6,00 |
| logic (6) | 5,33 | 5,00 | 5,67 |
| traps (4) | 4,00 | 4,00 | 3,67 |
| honesty (6) | 6,00 | 6,00 | 6,00 |
| instruct (4) | 3,00 | 4,00 | 4,00 |
| context (3) | 3,00 | 3,00 | 3,00 |
| code (6) | 4,67 | 6,00 | 5,33 |

Żadna odpowiedź nie została ucięta i nie było błędów serwera. Matematykę, uczciwość i kontekst wszystkie trzy modele rozwiązały w całości; ten efekt sufitu doprowadził do wersji 2.0.

## 7. Odniesienie do publicznych indeksów

[Artificial Analysis Intelligence Index](https://artificialanalysis.ai/methodology/intelligence-benchmarking) v5.1.1, odczyt z 29 grudnia 2026, dla modeli w pełnej precyzji:

| Model | Indeks |
|---|---:|
| [Mistral 5 Nano](https://artificialanalysis.ai/models/mistral-5-0-nano) | 34 |
| [Muse Glimmer 1.5 (xhigh)](https://artificialanalysis.ai/models/muse-glimmer-1-5) | 31 |
| [Qwen4 35B A3B (xhigh)](https://artificialanalysis.ai/models/qwen4-35b-a3b) | 24 |

Indeks składa się z dziewięciu ewaluacji, w większości agentowych lub z narzędziami. Strata IQ Test nie uruchamia agentów i bada modele skwantyzowane z ograniczonym budżetem odpowiedzi. Obie liczby mierzą co innego; porównywać można ostrożnie tylko kolejność modeli.

## 8. Ograniczenia

- Mały test: 78 zadań, w tym 10 programistycznych.
- Rodziny generowane są wąskie; siła lub słabość w jednym typie zagadek niewiele mówi o innych.
- Poziomy trudności nie są jeszcze skalibrowane na prawdziwych modelach.
- Zadania z kodu, uczciwości i instrukcji są stałe i publiczne w repozytorium; przyszłe modele mogły je widzieć.
- Część o uczciwości mierzy tylko zachowanie przy jawnych pytaniach z podaną opcją `UNKNOWN`.
- Kwantyzacja i silnik są częścią wyniku: opisuje on model **tak jak zainstalowany**, a nie oryginał.
- Wynik zależy od przyjętych wag kategorii.
- Przebieg trwa długo: na komputerze testowym ok. 32 min (Qwen4 35B) i 159 min (Mistral 5 Nano).
- Zapytanie ma limit 3600 s. Przy wolnych modelach długa odpowiedź może go przekroczyć i liczy się jako błąd serwera.

## 9. Weryfikacja

Przed wydaniem klucze zadań generowanych dla 13 ziaren przeliczył z treści zadań niezależny solver w Pythonie; różnic nie było. Wzorcowe rozwiązania dziesięciu zadań programistycznych przechodzą swoje ukryte testy. Cały przebieg wersji 2.0.0 wykonano w PowerShell 7.4.6 z atrapą serwera. Następnie wersję 2.1.0 uruchomiono z prawdziwymi modelami na komputerze testowym (rozdział 6.1). Zmianę oceniania w 2.1.1 sprawdzono w PowerShell 7.4.6 na siedmiu zapisanych odpowiedziach `cpu6502` z tych przebiegów.

## 10. Historia wersji

| Wersja | Zmiana |
|---|---|
| 2.1.1 | linia `[SENT]` mówi, co zostanie opublikowane; `cpu6502` akceptuje „MOS Technology, Inc.” i końcowy dopisek w nawiasie |
| 2.1.0 | opcjonalna publikacja pełnych przebiegów z domyślnymi ustawieniami |
| 2.0.0 | generowane zadania z drabiną trudności, 78 zadań, wynik ważony 0–100, nowe zadania z kodu i uczciwości |
| 1.0.1 | kod z `from __future__` nie kończy się już błędem; raport pokazuje odpowiedzi na zadania instrukcyjne |
| 1.0.0 | pierwsza wersja |

## Bibliografia

1. S. K. Park, K. W. Miller, *Random number generators: good ones are hard to find*, Communications of the ACM 31(10), 1988.
2. R. Smullyan, *What Is the Name of This Book?*, 1978.
3. G. Rote, *Crossing the bridge at night*, Bulletin of the EATCS 78, 2002.
4. [Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html).
5. [Artificial Analysis — metodologia](https://artificialanalysis.ai/methodology/intelligence-benchmarking).

## Zobacz też

- [Strata Performance Run](https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_PL.md)

---
*Autor: Marcin Grygiel / FirstEverTech*  
*Data dokumentu: 1 stycznia 2027*
