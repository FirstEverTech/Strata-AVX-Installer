<p align="left">
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇬🇧 English</a> |
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_PL.md">🇵🇱 Polski</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=de&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇩🇪 Deutsch</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=fr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇫🇷 Français</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=es&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇪🇸 Español</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=pt&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇧🇷 Português</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=nl&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇳🇱 Nederlands</a>
  <br>
  <a href="https://translate.google.com/translate?sl=en&tl=zh-CN&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇨🇳 中文</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ja&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇯🇵 日本語</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ko&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇰🇷 한국어</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=it&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇮🇹 Italiano</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=tr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇹🇷 Türkçe</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ar&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇸🇦 العربية</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=hi&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇮🇳 हिन्दी</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ru&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/STRATA_PERFORMANCE_RUN_1.0_EN.md">🇷🇺 Русский</a>
</p>

# Strata Performance Run — automatyczny benchmark wersji silnika Strata

**Wersja:** 1.0  
**Data:** 22 grudnia 2026  
**Projekt:** [FirstEverTech/Strata-AVX-Installer](https://github.com/FirstEverTech/Strata-AVX-Installer)  
**Skrypt:** `strata-performance-run.ps1`

## Cel

Automatyzacja wbudowanego `strata_benchmark.py` (wersja 1.4.1) na **każdej zbudowanej wersji Strata** na jednej maszynie. Skrypt uruchamia każdy build silnika, wykonuje benchmark kilka razy, zatrzymuje serwer i tworzy zbiorczą tabelę wydajności (`strata-performance.md`) oraz szczegółowy CSV ze statystykami per-run.

Zakres obejmuje **wszystkie buildy Strata znalezione** w katalogu głównym instalacji (foldery `Strata-<version>-avx-<cuda|hip>-<x>` tworzone przez instalator). Każdy build jest testowany z tą samą referencyjną konfiguracją uruchomienia, tym samym modelem, tym samym oknem kontekstu i tą samą procedurą benchmarku.

`LOCAL_LLM_BENCHMARK_1.4.1_EN.md` **nie wymaga aktualizacji**. Runner wydajności steruje istniejącym skryptem benchmarku i jego wyjściem w schemacie 2; nie zmienia protokołu benchmarku.

## Co robi skrypt

Dla każdego folderu builda znalezionego w `-Root` (domyślnie `C:\AI`), od najstarszej wersji:

1. **Uruchamia model** za pomocą `launch.ps1` builda i konfiguracji uruchomienia (`<ModelId>.json`), tak samo jak menu tray.
2. **Czeka**, aż serwer odpowie na `/v1/models`.
3. **Uruchamia `strata_benchmark.py`** `-Runs` razy pod rząd z `--no-publish` (nic nie jest nigdzie wysyłane).
4. **Zatrzymuje serwer** i zwalnia pamięć GPU.
5. Po zakończeniu wszystkich buildów zapisuje **średnią z przebiegów** każdej wersji do:
   - `<Root>\Strata-data\files\strata-performance.md` — ta sama tabela co `data/strata-performance.md` w repozytorium (wgraj ją ręcznie),
   - `<Root>\Strata-data\files\performance-run\details.csv` — każdy przebieg, min, max i odchylenie standardowe.

Przebieg można **przerwać (Ctrl+C) i wznowić**: zakończone przebiegi są zapisywane w `state.json` i nie są powtarzane (użyj `-Fresh`, aby zacząć od nowa).

## Kluczowe decyzje projektowe

### Jedna referencyjna konfiguracja uruchomienia dla wszystkich wersji

Starsze buildy często **nie mają** `<ModelId>.json` (jest on zapisywany, gdy model jest instalowany do tego folderu builda), a konfiguracje różnych buildów mogą różnić się argumentami silnika. Skrypt bierze więc **najnowszy build, który ma konfigurację**, jako referencję i tworzy konfigurację testową dla każdego builda, podmieniając tylko pola specyficzne dla builda:

- `exe`, `cwd`, `log`, `lib_dirs`, `port`

Wszystko inne — argumenty silnika, model, drafting, obrazy, narzędzia — jest **identyczne dla wszystkich wersji**. Same buildy nie są modyfikowane; konfiguracje testowe są zapisywane w `performance-run\configs`.

### Przebiegi rozgrzewkowe są odrzucane

Pierwsze przebiegi po starcie modelu są wolniejsze (cache plików, taktowanie GPU). Skrypt wykonuje `-WarmupRuns` (domyślnie **2**) przebiegi benchmarku zaraz po gotowości modelu i **odrzuca** je przed zbieraniem liczonych próbek.

### Wykrywanie wersji silnika

Wersja silnika jest odczytywana z `<exe> --version` (instalator wypisuje tę samą linię), z tymczasowym dodaniem `lib_dirs` builda do `PATH`. Wartość ta jest zapisywana w tabeli wyników jako **Strata Engine**.

### Metadane sprzętowe

Przed każdym przebiegiem benchmarku `hardware.json` (obok skryptu benchmarku) jest aktualizowany o wersję Strata, wersję silnika, ID modelu i okno kontekstu — benchmark odczytuje z niego wersję Strata. Nazwa GPU i wersja sterownika są odczytywane raz przez `nvidia-smi` i używane dla wszystkich buildów.

## Adaptery runtime/API

Runner wydajności nie komunikuje się z API sam. Każde zapytanie deleguje do `strata_benchmark.py`, który obsługuje poniższe adaptery. Runner kontroluje tylko cykl życia serwera (start, oczekiwanie na gotowość, stop).

| Runtime | API używane przez benchmark | Dane czasowe |
|---|---|---|
| Strata | OpenAI-compatible `/v1/models`, `/v1/chat/completions`; opcjonalnie `/props` | Używa obiektu `timings` z odpowiedzi, gdy jest zwrócony. |
| llama.cpp | OpenAI-compatible API | Używa `timings.prompt_per_second` i `timings.predicted_per_second`. |
| KoboldCpp | OpenAI-compatible `/v1/` API | Używa `timings` w stylu llama.cpp tylko wtedy, gdy testowany build je zwraca. Należy to zweryfikować na testowanym wydaniu. |
| Jan | OpenAI-compatible `/v1/` API | Używa `timings` w stylu llama.cpp tylko wtedy, gdy testowany build je zwraca. Należy to zweryfikować na testowanym wydaniu. |
| LocalAI | OpenAI-compatible API | Używa pól czasowych silnika tylko wtedy, gdy wybrany backend je zwraca. Sama zgodność API nie gwarantuje dostępności czasów. |
| Magnitude | OpenAI-compatible API pod `/inference/v1/` | Używa `timings` w stylu llama.cpp zwracanych w odpowiedzi chat completion. Wymaga `--api-prefix /inference`. |
| Ollama | Natywne `/api/tags` i `/api/chat` | Używa `prompt_eval_count`, `prompt_eval_duration`, `eval_count` i `eval_duration` (nanosekundy). |
| LM Studio | Natywne REST `/api/v1/models` i `/api/v1/chat` | Udostępnia liczbę tokenów wejściowych/wyjściowych i tokeny/s generacji. Udokumentowany obiekt `stats` nie udostępnia czasu przetwarzania promptu; prefill t/s jest więc niedostępny. |

Runner wydajności testuje **tylko buildy Strata**. Pozostałe adaptery wymieniono dla informacji: `strata_benchmark.py` potrafi je benchmarkować, ale runner nie uruchamia ani nie zatrzymuje tych serwerów.

## Wymagania

- Python 3; benchmark używa tylko biblioteki standardowej Pythona.
- Co najmniej jeden folder builda Strata (`Strata-<version>-avx-<cuda|hip>-<x>`) w `-Root`.
- Referencyjna konfiguracja uruchomienia (`<ModelId>.json`) w najnowszym buildzie, który ją ma, lub podana jawnie przez `-Reference`.
- `strata_benchmark.py` w `<Root>\Strata-data\files\` (instalator kopiuje go tam).
- Model już zainstalowany w buildach Strata (runner nie pobiera, nie konwertuje ani nie ładuje modeli).

Runner nie konfiguruje ładowania modelu, rozmiaru kontekstu, offloadu GPU, wątków CPU, KV cache ani innych ustawień inferencji. Muszą być one ustawione w konfiguracji uruchomienia / runtime, dokładnie tak, jak zrobiłoby to menu tray.

## Procedura testu

| Tryb | Rozmiary promptu | Przebiegi na rozmiar |
|---|---|---|
| `quick` | 1K i 8K tokenów | 2 zimne + 2 ciepłe |
| `full` | 1K, 8K i 32K tokenów | 3 zimne + 3 ciepłe |

Każde zapytanie używa temperatury 0 i prosi o maksymalnie 96 wygenerowanych tokenów. Benchmark wykonuje rozgrzewkę i kalibrację liczby tokenów przed zbieraniem próbek. Tekst promptu jest generowany deterministycznie, z wyjątkiem nonce per-run.

- **Przebiegi zimne:** każdy przebieg używa świeżego nonce i tym samym nowego promptu, więc ponowne użycie cache promptu jest unikane w takim zakresie, w jakim pozwala runtime.
- **Przebiegi ciepłe:** powtarzają ostatni zimny prompt, aby zmierzyć zachowanie cache promptu i przepustowość dekodowania.
- **Wynik prefill:** liczony z czasów silnika z przebiegów zimnych; ciepłe wartości prefill nie są używane do wyniku.
- **Wynik decode:** mediana z poprawnych przebiegów zimnych i ciepłych.
- **Klucz rankingu:** decode t/s i prefill t/s przy rozmiarze promptu 8K.

Runner wydajności wywołuje tę procedurę `-Runs` razy na build, a następnie liczy **średnią z przebiegów** dla publikowanej tabeli. Przebiegi rozgrzewkowe wykonywane przez sam runner (`-WarmupRuns`, domyślnie 2) są odrzucane przed rozpoczęciem liczonych przebiegów; są one oddzielne od rozgrzewki wewnątrz benchmarku.

## Uruchamianie runnera wydajności

### Parametry

| Parametr | Domyślnie | Opis |
|---|---|---|
| `-Root` | `C:\AI` | Katalog główny instalacji. |
| `-ModelId` | `qwen4-35b-a3b` | Model do testu (id konfiguracji `<build>\<ModelId>.json`). |
| `-Runs` | `5` | Liczba przebiegów benchmarku na wersję. |
| `-Mode` | `quick` | Tryb benchmarku przekazywany jako `--mode` (`quick` lub `full`). |
| `-Versions` | wszystkie | Tylko te wersje Strata, np. `-Versions 0.2.33,0.2.36.1`. |
| `-Port` | `8080` | Port serwera. |
| `-Benchmark` | `<Root>\Strata-data\files\strata_benchmark.py` | Ścieżka skryptu benchmarku. |
| `-ExpectedBenchmark` | `1.4.1` | Wersja benchmarku, dla której napisano skrypt (inna daje tylko ostrzeżenie). |
| `-ReadyTimeoutMin` | `10` | Minuty oczekiwania na załadowanie modelu. |
| `-Reference` | najnowsza konfiguracja | Konfiguracja uruchomienia użyta jako szablon dla wszystkich wersji. |
| `-WarmupRuns` | `2` | Przebiegi benchmarku zaraz po starcie, odrzucane. |
| `-CooldownSec` | `10` | Pauza między dwoma przebiegami, sekundy. |
| `-StopRunning` | — | Zatrzymaj model, który już nasłuchuje na porcie. |
| `-Fresh` | — | Zapomnij zakończone przebiegi wybranych buildów i zmierz je ponownie. |
| `-DryRun` | — | Tylko wypisz wykryte buildy, sprawdź benchmark i konfiguracje, potem zakończ. |

### Strata (wszystkie buildy)

```powershell
.\strata-performance-run.ps1
```

### Strata (wybrane wersje, tryb full, 3 przebiegi)

```powershell
.\strata-performance-run.ps1 -Versions 0.2.33,0.2.36.1 -Mode full -Runs 3
```

### Strata (dry run)

```powershell
.\strata-performance-run.ps1 -DryRun
```

### Strata (konkretna konfiguracja referencyjna)

```powershell
.\strata-performance-run.ps1 -Reference C:\AI\Strata-0.2.36.1-avx-cuda-13.0\qwen4-35b-a3b.json
```

### Strata (zatrzymanie modelu już uruchomionego na porcie)

```powershell
.\strata-performance-run.ps1 -StopRunning
```

Domyślnym adapterem API używanym przez runner jest adapter Strata z `strata_benchmark.py`. Runner przekazuje do benchmarku `--port`, `--mode` i `--no-publish`; nie przekazuje `--runtime`, `--api-prefix` ani `--model`, ponieważ konfiguracja uruchomienia już opisuje serwer.

## Czasy silnika i polityka publikacji

Runner wydajności nigdy nie publikuje. Zawsze wywołuje `strata_benchmark.py` z `--no-publish` i nic nie wysyła do GitHub Issue #1 ani pod żaden inny endpoint. `submission.json` wyprodukowany przez benchmark pozostaje lokalnie w folderze benchmarku.

Wynik kwalifikuje się do tabeli wydajności tylko wtedy, gdy benchmark zwrócił zarówno wynik decode, jak i prefill dla testu 8K z czasów dostarczonych przez silnik. Runner sprawdza `results.json` pod kątem `score.decode_tps_8k` i `score.prefill_tps_8k`; przebieg bez nich jest traktowany jako nieudany i nie jest liczony.

Udokumentowane natywne statystyki v1 LM Studio udostępniają obecnie tokeny/s generacji i liczbę tokenów wejściowych, ale nie czas przetwarzania promptu. Benchmark zapisuje więc swoje dostępne dane lokalnie i nie publikuje niekompletnego wyniku rankingu 8K. Runner wydajności nie testuje LM Studio.

KoboldCpp, Jan i LocalAI udostępniają API zgodne z OpenAI, ale obecność zgodności z OpenAI nie dowodzi, że ich odpowiedź zawiera rozszerzenie `timings` z llama.cpp. Jeśli wybrane wydanie/backend pomija te pola, przebieg jest zapisywany lokalnie, a publikacja jest odrzucana. Jest to celowe; żaden syntetyczny czas prefill nie jest wnioskowany z TTFT ani całkowitego czasu żądania.

Magnitude zwraca `timings` w stylu llama.cpp w odpowiedzi chat completion. Gdy te pola są obecne, przebieg kwalifikuje się do publikacji na tych samych zasadach co llama.cpp. Runner wydajności nie testuje Magnitude.

## Pliki wyjściowe

Każdy przebieg benchmarku tworzy folder z datą i czasem w `<Root>\Strata-data\files\benchmark-results\`, zawierający:

- `results.json` — kompletny wynik i próbki per-run;
- `submission.json` — kompaktowy payload schematu 2 do publikacji na GitHub;
- `report.md` — czytelny raport;
- `samples.csv` — pomiary per-request.

Wspólny `history.csv` jest dopisywany w katalogu wyjściowym. Raport zawiera tożsamość runtime/API, opcjonalną wartość `cpu_kernels` oraz, gdy podano, SHA-256 pliku modelu.

Po zakończeniu wszystkich buildów runner wydajności tworzy:

- **`strata-performance.md`** — tabelę wydajności z jednym wierszem na wersję Strata:
  - Strata Version, Strata Engine, Driver Version, GPU Runtime (CUDA x.y / ROCm), Decode 8k (t/s), Prefill 8k (t/s).
  - Wartości to **średnia z przebiegów**; `?` oznacza brak testu lub niekompletny wynik.
  - Tabela jest sortowana od najnowszej wersji.
  - Linia modelu zawiera link do repozytorium GGUF, gdy model to `qwen4-35b-a3b` (Qwen4 35B A3B IQ4_XS, kontekst 128K).
- **`details.csv`** — per wersja: runtime, silnik, sterownik, przebiegi, decode mean/min/max/SD, prefill mean/min/max/SD oraz surowe wartości per-run.
- **Podsumowanie w konsoli** — ta sama tabela, z kolumną **spread** (decode min–max i względny rozrzut). Rozrzut powyżej 5% jest oznaczany na żółto z komunikatem "high spread, repeat".

Skrypt wypisuje także ścieżkę folderów benchmarku i łączny czas wykonania.

## Publikacja na GitHub i Apps Script

Runner wydajności nie publikuje. Używa `--no-publish` przy każdym wywołaniu benchmarku, więc `Code_1.1.1.gs` i tabela Issue #1 nie są ruszane.

Wersja 1.4.1 benchmarku zachowuje **schemat 2** oraz istniejący endpoint i format tabeli w [Issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1). `Code_1.1.1.gs` nie wymaga zmian dla tej automatyzacji: już akceptuje schemat 2, pola nazwy/wersji silnika i wyniki 8K z czasów silnika.

Apps Script nadal odrzuca zgłoszenia oparte tylko na czasie zegarowym lub niekompletne. Dodatkowe pola, takie jak `runtime_api`, `model_sha256`, `api_prefix` i `cpu_kernels`, są zawarte w lokalnych plikach wyników; obecna publiczna tabela ich nie wyświetla.

## Interpretacja i ograniczenia

To jest **porównanie na poziomie runtime wersji silnika Strata**, a nie czyste porównanie ISA. Różne buildy Strata mogą używać różnych flag kompilatora, kernelów, buildów CUDA/ROCm, szablonów czatu, polityk batchowania, implementacji cache i ustawień domyślnych. Szybszy wynik sam w sobie nie dowodzi, że AVX lub AVX2 spowodowało różnicę.

Dla sensownego porównania utrzymuj stałe, gdzie to możliwe, i zapisuj wszelkie różnice:

- dokładny plik GGUF i SHA-256;
- CPU, GPU, RAM, OS, sterownik oraz wersje CUDA/ROCm;
- okno kontekstu, offload GPU i liczba wątków CPU;
- typy KV-cache, Flash Attention, rozmiary batch i micro-batch;
- szablon czatu, tekst promptu, ustawienia próbkowania i tryb rozumowania.

Runner wydajności zapisuje w tabeli **wersję silnika** (z `--version`), **sterownik GPU** i **GPU runtime**, ale nie normalizuje różnic w flagach kompilatora, kernelach, buildach CUDA, politykach batchowania ani implementacjach cache. Zgodna liczba `--gpu-layers` nie jest dowodem równoważnego offloadu między runtime'ami; opcja jest tylko metadanymi raportu.

Przy porównaniu buildów z różnymi celami CUDA (np. `cuda-13.0` vs `cuda-12.8`) zauważ, że runner mapuje `lib_dirs` na pasujący folder toolkitu, gdy istnieje; w przeciwnym razie ostrzega i zostawia biblioteki referencyjne. To różnica metadanych, a nie kontrolowana zmienna.

Zostaw komputer bezczynny podczas działania skryptu — inne obciążenie obniża wyniki.

### Uwagi do porównania AVX vs AVX2

Niższy `STRATA_ISA_FLOOR` tylko pozwala starszemu CPU uruchomić build; nie gwarantuje, że ścieżka AVX1 zostanie wykonana na hoście z AVX2. Silnik nadal może domyślnie wybierać kernely AVX2. Użyj `STRATA_FORCE_ISA=avx`, gdy celem jest faktyczne wykonanie ścieżki AVX1 na CPU z AVX2.

Nie łącz `STRATA_PORTABLE=ON` z `STRATA_ISA_FLOOR=avx`; CMake odrzuca taką kombinację.

Zapisuj rzeczywistą linię `CPU expert kernels: ...` z logu silnika dla każdego przebiegu i przekazuj ją do benchmarku przez `--cpu-kernels`. Przebieg bez tej linii nie może być użyty do twierdzenia o efekcie ISA, bo wykonana ścieżka jest nieznana. Runner wydajności nie przekazuje `--cpu-kernels`; jeśli potrzebujesz tego pola, dodaj je do wywołania benchmarku lub uruchom `strata_benchmark.py` ręcznie.

Dla przebiegów z natywnym packiem użyj `--spec 2` lub wyżej. Natywny pack odrzuca `--spec 0` przed załadowaniem.

API musi osiągnąć gotowość w udokumentowanym oknie czasu; w przeciwnym razie przebieg jest błędem startu, a nie wynikiem przepustowości. Runner wydajności traktuje model, który nie stanie się gotowy w ciągu `-ReadyTimeoutMin`, jako pominiętą wersję i wypisuje ostatnie linie jej logu serwera.

## Odwołania API

- [Strata AVX Installer](https://github.com/FirstEverTech/Strata-AVX-Installer)
- [llama.cpp server API and timing fields](https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md)
- [LM Studio REST API](https://lmstudio.ai/docs/developer/rest)
- [Ollama API timing fields](https://github.com/ollama/ollama/blob/main/docs/api/usage.mdx)
- [KoboldCpp API overview](https://koboldcpp.net/docs/api/overview/)
- [Jan Local API Server](https://docs.jan.ai/desktop/api-server)
- [LocalAI API and GGUF backends](https://localai.io/docs/faq/)
- [Magnitude](https://github.com/FirstEverTech/Strata-AVX-Installer) — lokalny serwer inferencji udostępniający API zgodne z OpenAI pod `/inference/v1/`

---

*Autor: Marcin Grygiel / FirstEverTech*  
*Wersja runnera wydajności: 1.0 (22 grudnia 2026)*