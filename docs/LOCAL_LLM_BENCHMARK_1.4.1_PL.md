<p align="left">
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_EN.md">🇬🇧 English</a> |
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_PL.md">🇵🇱 Polski</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=de&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_PL.md">🇩🇪 Deutsch</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=fr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_PL.md">🇫🇷 Français</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=es&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_PL.md">🇪🇸 Español</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=pt&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_PL.md">🇧🇷 Português</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=nl&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_PL.md">🇳🇱 Nederlands</a>
  <br>
  <a href="https://translate.google.com/translate?sl=pl&tl=zh-CN&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_PL.md">🇨🇳 中文</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=ja&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_PL.md">🇯🇵 日本語</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=ko&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_PL.md">🇰🇷 한국어</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=it&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_PL.md">🇮🇹 Italiano</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=tr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_PL.md">🇹🇷 Türkçe</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=ar&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_PL.md">🇸🇦 العربية</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=hi&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_PL.md">🇮🇳 हिन्दी</a> |
  <a href="https://translate.google.com/translate?sl=pl&tl=ru&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.4.1_PL.md">🇷🇺 Русский</a>
</p>

# Local LLM Benchmark 1.4.1 — benchmark wielu środowisk

**Wersja:** 1.4.1  
**Data:** 18 grudnia 2026  
**Projekt:** [FirstEverTech/Strata-AVX-Installer](https://github.com/FirstEverTech/Strata-AVX-Installer)  
**Wyniki:** [GitHub Issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1)

## Cel

Benchmark tego samego lokalnego modelu GGUF przez różne środowiska inferencji przy użyciu jednej procedury testowej. Wersja 1.4.1 rozszerza benchmark 1.4.0 o pole metadanych `--cpu-kernels` oraz doprecyzowanie protokołu dla porównań AVX vs AVX2, zachowując istniejący format publikacji na GitHubie.

Zakres obejmuje **osiem środowisk** (siedem alternatyw dla Straty):

1. Strata
2. llama.cpp
3. LM Studio
4. Ollama
5. KoboldCpp
6. Jan
7. LocalAI
8. Magnitude

Wsparcie GGUF nie gwarantuje, że każda architektura, rewizja modelu czy kwantyzacja jest obsługiwana przez każde środowisko. Każdy dokładny plik modelu musi zostać przetestowany w docelowym środowisku przed uruchomieniem benchmarku.

## Adaptery runtime/API

| Środowisko | API używane przez benchmark | Dane timingów |
|---|---|---|
| Strata | OpenAI-compatible `/v1/models`, `/v1/chat/completions`; opcjonalnie `/props` | Używa obiektu `timings` z odpowiedzi, gdy jest zwrócony. |
| llama.cpp | OpenAI-compatible API | Używa `timings.prompt_per_second` i `timings.predicted_per_second`. |
| KoboldCpp | OpenAI-compatible `/v1/` API | Używa `timings` w stylu llama.cpp tylko jeśli działający build je zwraca. Trzeba to zweryfikować na testowanym wydaniu. |
| Jan | OpenAI-compatible `/v1/` API | Używa `timings` w stylu llama.cpp tylko jeśli działający build je zwraca. Trzeba to zweryfikować na testowanym wydaniu. |
| LocalAI | OpenAI-compatible API | Używa pól timingów silnika tylko jeśli wybrany backend je zwraca. Sama kompatybilność API nie gwarantuje dostępności timingów. |
| Magnitude | OpenAI-compatible API pod `/inference/v1/` | Używa `timings` w stylu llama.cpp zwracanych w odpowiedzi chat completion. Wymaga `--api-prefix /inference`. |
| Ollama | Natywne `/api/tags` i `/api/chat` | Używa `prompt_eval_count`, `prompt_eval_duration`, `eval_count` i `eval_duration` (nanosekundy). |
| LM Studio | Natywne REST `/api/v1/models` i `/api/v1/chat` | Udostępnia liczbę tokenów wejściowych/wyjściowych i tokeny/s generacji. Udokumentowany obiekt `stats` nie udostępnia czasu przetwarzania promptu; prefill t/s jest więc niedostępny. |

Natywne API LM Studio v1 jest udokumentowane dla LM Studio 0.4.0 i nowszych. Szybkość generacji można zapisać lokalnie, ale run nie może zostać opublikowany do tabeli rankingu Issue #1, dopóki przyszła wersja API nie udostępni również wymaganego timingu prefill.

Magnitude udostępnia swoje OpenAI-compatible API pod prefiksem ścieżki `/inference` (np. `http://127.0.0.1:10100/inference/v1/models`). Przy benchmarku Magnitude należy podać `--api-prefix /inference`. ID modelu jest zwracane przez `/inference/v1/models` i można je wybrać jawnie przez `--model`.

## Wymagania

- Python 3; benchmark używa tylko biblioteki standardowej Pythona.
- Lokalny serwer inferencji z już załadowanym docelowym modelem GGUF.
- Obsługiwany endpoint API osiągalny z hosta benchmarku.
- Do publicznej publikacji: timingi dostarczone przez silnik dla prefill 8K i decode.

Benchmark nie pobiera, nie konwertuje ani nie ładuje modeli. Ładowanie modelu, rozmiar kontekstu, offload GPU, wątki CPU, KV cache i inne ustawienia inferencji muszą być skonfigurowane w samym środowisku.

Dla Ollamy benchmark wymusza `num_ctx` w żądaniu chat na co najmniej `32768 + 96 + 64` tokenów, żeby prompty 8K i 32K nie zostały po cichu docięte przez domyślny kontekst 4096 tokenów w Ollamie. Dla LM Studio skonfigurowany `context_length` załadowanej instancji jest przekazywany w żądaniu, gdy jest dostępny.

## Procedura testowa

| Tryb | Rozmiary promptu | Runy na rozmiar |
|---|---|---|
| `quick` | 1K i 8K tokenów | 2 cold + 2 warm |
| `full` | 1K, 8K i 32K tokenów | 3 cold + 3 warm |

Każde żądanie używa temperatury 0 i prosi o maksymalnie 96 wygenerowanych tokenów. Benchmark wykonuje warm-up i kalibrację liczby tokenów przed zbieraniem próbek. Tekst promptu jest generowany deterministycznie poza nonce na run.

- **Runy cold:** każdy run używa świeżego nonce i tym samym nowego promptu, więc ponowne użycie cache promptu jest unikane tak dalece, jak pozwala środowisko.
- **Runy warm:** powtarzają ostatni prompt cold, żeby zmierzyć zachowanie cache promptu i przepustowość decode.
- **Wynik prefill:** liczony z timingów silnika dla runów cold; wartości prefill dla warm nie są używane do wyniku.
- **Wynik decode:** mediana po ważnych runach cold i warm.
- **Klucz rankingu:** decode t/s i prefill t/s przy rozmiarze promptu 8K.

Benchmark zapisuje rzeczywiste liczby tokenów promptu zwrócone przez środowisko. Różne szablony czatu lub opakowania promptu po stronie środowiska mogą zmieniać liczbę tokenów nawet przy identycznym tekście promptu użytkownika. Dlatego należy zapisać konfigurację środowiska i modelu i nie zakładać identycznej tokenizacji między produktami.

## Uruchomienie benchmarku

Domyślnym adapterem API jest OpenAI-compatible. Użyj `--runtime` do wyboru adaptera natywnego, gdy jest wymagany, `--api-prefix` dla serwerów udostępniających API pod prefiksem ścieżki (Magnitude) oraz `--model` do wyboru konkretnego modelu, gdy serwer wymienia więcej niż jeden.

### Strata

```powershell
py -3 .\strata_benchmark.py --runtime strata --host 127.0.0.1 --port 8080 --mode quick --no-publish
```

### llama.cpp

```powershell
py -3 .\strata_benchmark.py --runtime llama.cpp --host 127.0.0.1 --port 8080 --mode quick --no-publish --engine-version bXXXX
```

### LM Studio

```powershell
py -3 .\strata_benchmark.py --runtime lm-studio --host 127.0.0.1 --port 1234 --mode quick --no-publish
```

### Ollama

```powershell
py -3 .\strata_benchmark.py --runtime ollama --host 127.0.0.1 --port 11434 --mode quick --no-publish
```

Jeśli Ollama ma więcej niż jeden pobrany model, wybierz załadowany jawnie:

```powershell
py -3 .\strata_benchmark.py --runtime ollama --host 127.0.0.1 --port 11434 --model qwen2.5:14b --mode quick --no-publish
```

Benchmark wymusza `num_ctx` na co najmniej 32K+96+64 tokenów, żeby prompty 8K i 32K nie zostały docięte przez domyślny kontekst 4096 tokenów w Ollamie.

### KoboldCpp

```powershell
py -3 .\strata_benchmark.py --runtime koboldcpp --host 127.0.0.1 --port 5001 --mode quick --no-publish --engine-version YOUR_VERSION
```

### Jan

```powershell
py -3 .\strata_benchmark.py --runtime jan --host 127.0.0.1 --port 1337 --mode quick --no-publish --engine-version YOUR_VERSION
```

### LocalAI

```powershell
py -3 .\strata_benchmark.py --runtime localai --host 127.0.0.1 --port 8080 --mode quick --no-publish --engine-version YOUR_VERSION
```

### Magnitude

Magnitude udostępnia OpenAI-compatible API pod `/inference`. Podaj `--api-prefix /inference`:

```powershell
py -3 .\strata_benchmark.py --host 127.0.0.1 --port 10100 `
    --api-prefix /inference --runtime auto `
    --engine-name Magnitude --engine-version local `
    --mode quick --no-publish
```

Jeśli serwer wymienia więcej niż jeden model, wybierz go przez `--model`. ID modelu jest zwracane przez `http://127.0.0.1:10100/inference/v1/models`.

```powershell
py -3 .\strata_benchmark.py --host 127.0.0.1 --port 10100 `
    --api-prefix /inference --model local:qwen4-35b-a3b-iq4_xs:177c4638b254 `
    --engine-name Magnitude --engine-version local `
    --mode quick --no-publish
```

Jeśli uwierzytelnianie jest włączone, dodaj `--api-key YOUR_KEY`. Skrypt czyta najpierw `LOCAL_LLM_API_KEY`, potem `STRATA_API_KEY`; alternatywnie podaj `--api-key` jawnie.

Aby zapisać dokładną tożsamość pliku GGUF, użyj albo:

```powershell
py -3 .\strata_benchmark.py --runtime llama.cpp --model-file "D:\Models\model.gguf" --no-publish
```

albo podaj wcześniej obliczony SHA-256:

```powershell
Get-FileHash "D:\Models\model.gguf" -Algorithm SHA256
py -3 .\strata_benchmark.py --runtime llama.cpp --model-sha256 YOUR_64_CHARACTER_SHA256 --no-publish
```

`--gpu-layers` zapisuje wartość w raporcie; **nie konfiguruje offloadu GPU**. Offload ustaw w parametrach startowych środowiska lub w ustawieniach modelu.

Aby zapisać rzeczywistą ścieżkę kerneli CPU raportowaną przez silnik, podaj `--cpu-kernels`:

```powershell
py -3 .\strata_benchmark.py --runtime strata --cpu-kernels "AVX-2" --no-publish
```

`--cpu-kernels` to tylko metadane; skrypt nie czyta logów silnika. Wartość pochodzi z linii `CPU expert kernels: ...` w logu silnika i jest zapisywana w wyniku oraz pokazywana w raporcie.

## Timingi silnika i polityka publikacji

Benchmark zapisuje wyniki lokalnie nawet wtedy, gdy środowisko nie udostępnia timingów silnika. Pomiary wall-clock zawierają narzut HTTP/API i nie wolno mieszać ich z wynikami zegara silnika.

Wynik kwalifikuje się do publikacji tylko wtedy, gdy:

- test 8K ma zarówno wynik decode, jak i prefill;
- wszystkie zmierzone próbki używają timingów dostarczonych przez silnik (nie fallback wall-clock);
- endpoint akceptuje istniejący payload schema 2.

Udokumentowane natywne statystyki LM Studio v1 obecnie podają tokeny/s generacji i liczbę tokenów wejściowych, ale nie czas przetwarzania promptu. Benchmark zapisuje więc dostępne dane lokalnie i nie publikuje niekompletnego wyniku rankingu 8K.

KoboldCpp, Jan i LocalAI udostępniają OpenAI-compatible API, ale obecność kompatybilności OpenAI nie dowodzi, że ich odpowiedź zawiera rozszerzenie `timings` llama.cpp. Jeśli wybrane wydanie/backend pomija te pola, run jest zapisywany lokalnie, a publikacja odrzucana. To celowe; żaden syntetyczny timing prefill nie jest wnioskowany z TTFT ani całkowitego czasu żądania.

Magnitude zwraca `timings` w stylu llama.cpp w odpowiedzi chat completion. Gdy te pola są obecne, run kwalifikuje się do publikacji na tych samych zasadach co llama.cpp.

## Pliki wyjściowe

Każdy run tworzy katalog ze znacznikiem czasu zawierający:

- `results.json` — pełny wynik i próbki per-run;
- `submission.json` — kompaktowy payload schema 2 do publikacji na GitHubie;
- `report.md` — raport czytelny dla człowieka;
- `samples.csv` — pomiary per-request.

Wspólny `history.csv` jest dopisywany w katalogu wyjściowym. Raport zawiera tożsamość runtime/API, opcjonalną wartość `cpu_kernels` oraz, gdy podano, SHA-256 pliku modelu.

## Publikacja na GitHubie i Apps Script

Wersja 1.4.1 zachowuje **schema 2** oraz istniejący endpoint i format tabeli w [Issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1). `Code_1.1.1.gs` nie wymaga zmian dla tego rozszerzenia: już akceptuje schema 2, pola engine name/version i wyniki 8K z timingami silnika.

Apps Script nadal odrzuca zgłoszenia wyłącznie wall-clock lub niekompletne. Dodatkowe pola takie jak `runtime_api`, `model_sha256`, `api_prefix` i `cpu_kernels` są zawarte w lokalnych plikach wyników; obecna publiczna tabela ich nie wyświetla.

## Interpretacja i ograniczenia

To porównanie na poziomie środowisk, nie czyste porównanie ISA. Różne środowiska mogą używać różnych flag kompilatora, kerneli, buildów CUDA, szablonów czatu, polityk batchowania, implementacji cache i ustawień domyślnych. Szybszy wynik sam w sobie nie dowodzi, że różnicę spowodowało AVX lub AVX2.

Dla sensownego porównania utrzymuj stałe, gdzie to możliwe, i zapisuj wszelkie różnice:

- dokładny plik GGUF i SHA-256;
- CPU, GPU, RAM, OS, sterownik i wersje CUDA/backend;
- okno kontekstu, offload GPU i liczbę wątków CPU;
- typy KV-cache, Flash Attention, rozmiary batch i micro-batch;
- szablon czatu, tekst promptu, ustawienia samplingu i tryb rozumowania.

Zgodna liczba `--gpu-layers` nie jest dowodem równoważnego offloadu między środowiskami. Opcja jest tylko metadanymi raportu.

Przy porównaniu Magnitude ze Stratą lub llama.cpp należy pamiętać, że Magnitude może używać innego backendu, ścieżki kompilacji kerneli i konfiguracji speculative decoding. Benchmark mierzy to, co raportuje działający serwer; nie normalizuje tych różnic.

### Notatki do porównania AVX vs AVX2

Niższy `STRATA_ISA_FLOOR` tylko pozwala starszemu CPU wystartować build; nie gwarantuje, że na hoście z AVX2 wykona się ścieżka AVX1. Silnik nadal może domyślnie dispatchować kernels AVX2. Użyj `STRATA_FORCE_ISA=avx`, gdy celem jest faktyczne wykonanie ścieżki AVX1 na CPU z AVX2.

Nie łącz `STRATA_PORTABLE=ON` z `STRATA_ISA_FLOOR=avx`; CMake odrzuca tę kombinację.

Zapisuj rzeczywistą linię `CPU expert kernels: ...` z logu silnika dla każdego runu i przekazuj ją do benchmarku przez `--cpu-kernels`. Run bez tej linii nie może być użyty do twierdzenia o efekcie ISA, bo wykonana ścieżka jest nieznana.

Dla runów z native pack użyj `--spec 2` lub wyżej. Native pack odrzuca `--spec 0` przed ładowaniem.

API musi osiągnąć ready w udokumentowanym oknie czasu; w przeciwnym razie run jest błędem startu, nie wynikiem throughput. Błędy startu raportuj osobno od wyników throughput.

## Referencje API

- [Strata AVX Installer](https://github.com/FirstEverTech/Strata-AVX-Installer)
- [llama.cpp server API and timing fields](https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md)
- [LM Studio REST API](https://lmstudio.ai/docs/developer/rest)
- [Ollama API timing fields](https://github.com/ollama/ollama/blob/main/docs/api/usage.mdx)
- [KoboldCpp API overview](https://koboldcpp.net/docs/api/overview/)
- [Jan Local API Server](https://docs.jan.ai/desktop/api-server)
- [LocalAI API and GGUF backends](https://localai.io/docs/faq/)
- [Magnitude](https://github.com/FirstEverTech/Strata-AVX-Installer) — lokalny serwer inferencji udostępniający OpenAI-compatible API pod `/inference/v1/`

---

*Autor: Marcin Grygiel / FirstEverTech*  
*Wersja benchmarku: 1.4.1 (18 grudnia 2026)*