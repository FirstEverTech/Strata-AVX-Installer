<p align="left">
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.3.0_EN.md">🇬🇧 English</a> |
  <a href="https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.3.0_PL.md">🇵🇱 Polski</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=de&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.3.0_EN.md">🇩🇪 Deutsch</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=fr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.3.0_EN.md">🇫🇷 Français</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=es&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.3.0_EN.md">🇪🇸 Español</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=pt&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.3.0_EN.md">🇧🇷 Português</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=nl&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.3.0_EN.md">🇳🇱 Nederlands</a>
  <br>
  <a href="https://translate.google.com/translate?sl=en&tl=zh-CN&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.3.0_EN.md">🇨🇳 中文</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ja&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.3.0_EN.md">🇯🇵 日本語</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ko&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.3.0_EN.md">🇰🇷 한국어</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=it&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.3.0_EN.md">🇮🇹 Italiano</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=tr&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.3.0_EN.md">🇹🇷 Türkçe</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ar&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.3.0_EN.md">🇸🇦 العربية</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=hi&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.3.0_EN.md">🇮🇳 हिन्दी</a> |
  <a href="https://translate.google.com/translate?sl=en&tl=ru&u=https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/docs/LOCAL_LLM_BENCHMARK_1.3.0_EN.md">🇷🇺 Русский</a>
</p>

# Local LLM Benchmark 1.3.0 — benchmark wielu środowisk

**Wersja:** 1.3.0  
**Data:** 18 grudnia 2026  
**Projekt:** [FirstEverTech/Strata-AVX-Installer](https://github.com/FirstEverTech/Strata-AVX-Installer)  
**Wyniki:** [GitHub Issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1)

## Cel

Benchmarkowanie tego samego lokalnego modelu GGUF w różnych środowiskach inferencyjnych przy użyciu jednej procedury testowej. Wersja 1.3.0 rozszerza benchmark 1.2.0 poza Strata i zachowuje dotychczasowy format publikacji wyników na GitHubie.

Zakres obejmuje **siedem środowisk** (sześć alternatyw dla Strata):

1. Strata
2. llama.cpp
3. LM Studio
4. Ollama
5. KoboldCpp
6. Jan
7. LocalAI

Obsługa formatu GGUF nie gwarantuje obsługi każdej architektury, rewizji modelu ani kwantyzacji przez każde środowisko. Przed benchmarkiem należy sprawdzić możliwość załadowania dokładnie tego samego pliku modelu w danym runtime.

## Adaptery runtime/API

| Środowisko | API używane przez benchmark | Dane pomiarowe |
|---|---|---|
| Strata | OpenAI-compatible `/v1/models`, `/v1/chat/completions`; opcjonalnie `/props` | Wykorzystuje obiekt odpowiedzi `timings`, jeśli jest zwracany. |
| llama.cpp | OpenAI-compatible API | Wykorzystuje `timings.prompt_per_second` i `timings.predicted_per_second`. |
| KoboldCpp | OpenAI-compatible API `/v1/` | Wykorzystuje pola `timings` w formacie llama.cpp tylko wtedy, gdy zwraca je uruchomiona kompilacja. Należy to zweryfikować dla testowanej wersji. |
| Jan | OpenAI-compatible API `/v1/` | Wykorzystuje pola `timings` w formacie llama.cpp tylko wtedy, gdy zwraca je uruchomiona kompilacja. Należy to zweryfikować dla testowanej wersji. |
| LocalAI | OpenAI-compatible API | Wykorzystuje pomiary silnika tylko wtedy, gdy zwraca je wybrany backend. Sama zgodność API nie gwarantuje dostępności timingów. |
| Ollama | Natywne `/api/tags` i `/api/chat` | Wykorzystuje `prompt_eval_count`, `prompt_eval_duration`, `eval_count` i `eval_duration` (nanosekundy). |
| LM Studio | Natywne REST `/api/v1/models` i `/api/v1/chat` | Udostępnia liczbę tokenów wejścia/wyjścia i generację tokenów/s. Udokumentowany obiekt `stats` nie udostępnia czasu przetwarzania promptu, dlatego prefill t/s jest niedostępny. |

Natywne API LM Studio v1 jest udokumentowane dla LM Studio 0.4.0 i nowszych. Szybkość generowania może być zapisana lokalnie, ale wynik nie może zostać opublikowany w rankingu Issue #1, dopóki API nie udostępni również wymaganego czasu prefill.

## Wymagania

- Python 3; benchmark korzysta wyłącznie ze standardowej biblioteki Pythona.
- Lokalny serwer inferencyjny z wcześniej załadowanym docelowym modelem GGUF.
- Obsługiwany endpoint API dostępny z komputera uruchamiającego benchmark.
- Do publikacji: timing silnika dla prefill i decode przy promptcie 8K.

Benchmark nie pobiera, nie konwertuje ani nie ładuje modeli. Ładowanie modelu, rozmiar kontekstu, offload GPU, wątki CPU, KV cache i pozostałe ustawienia inferencji należy skonfigurować bezpośrednio w danym runtime.

## Procedura testowa

| Tryb | Rozmiary promptu | Liczba uruchomień na rozmiar |
|---|---|---|
| `quick` | 1K i 8K tokenów | 2 cold + 2 warm |
| `full` | 1K, 8K i 32K tokenów | 3 cold + 3 warm |

Każde żądanie używa temperature 0 i prosi o maksymalnie 96 tokenów wyjściowych. Przed pomiarami benchmark wykonuje warm-up i kalibrację liczby tokenów. Tekst promptu jest generowany deterministycznie, z wyjątkiem nonce zmienianego dla każdego przebiegu.

- **Cold runs:** każdy przebieg używa nowego nonce i w efekcie nowego promptu, aby w miarę możliwości uniknąć ponownego użycia prompt cache.
- **Warm runs:** ponownie używany jest ostatni prompt cold; mierzone jest zachowanie cache promptu i przepustowość decode.
- **Prefill score:** obliczany z timingów silnika dla przebiegów cold; wartości warm prefill nie są używane w wyniku.
- **Decode score:** mediana poprawnych przebiegów cold i warm.
- **Klucz rankingu:** decode t/s i prefill t/s dla promptu 8K.

Benchmark zapisuje rzeczywistą liczbę tokenów promptu zwróconą przez runtime. Różne chat templates lub dodatkowe instrukcje dodawane przez runtime mogą zmienić liczbę tokenów, nawet jeśli tekst promptu użytkownika jest identyczny. Dlatego należy zapisać wersję runtime i konfigurację modelu; nie należy zakładać identycznej tokenizacji we wszystkich produktach.

## Uruchamianie benchmarku

Domyślny adapter API obsługuje API zgodne z OpenAI. Dla środowisk wymagających natywnego API należy wskazać `--runtime`.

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

Jeśli włączone jest uwierzytelnianie, dodaj `--api-key YOUR_KEY`. Skrypt najpierw odczytuje `LOCAL_LLM_API_KEY`, a następnie `STRATA_API_KEY`; można też jawnie przekazać `--api-key`.

Aby zapisać tożsamość dokładnego pliku GGUF, użyj jednej z metod:

```powershell
py -3 .\strata_benchmark.py --runtime llama.cpp --model-file "D:\Models\model.gguf" --no-publish
```

lub podaj wcześniej obliczony SHA-256:

```powershell
Get-FileHash "D:\Models\model.gguf" -Algorithm SHA256
py -3 .\strata_benchmark.py --runtime llama.cpp --model-sha256 YOUR_64_CHARACTER_SHA256 --no-publish
```

`--gpu-layers` zapisuje wartość w raporcie, ale **nie konfiguruje offloadu GPU**. Offload należy ustawić we własnych parametrach uruchomieniowych lub ustawieniach modelu danego runtime'u.

## Timingi silnika i zasady publikacji

Benchmark zapisuje wyniki lokalnie również wtedy, gdy runtime nie udostępnia timingów silnika. Pomiary wall-clock obejmują narzut HTTP/API i nie mogą być mieszane z wynikami opartymi na zegarze silnika.

Wynik może zostać opublikowany tylko wtedy, gdy:

- test 8K zawiera zarówno wynik decode, jak i prefill;
- wszystkie mierzone próbki wykorzystują timing silnika (bez fallbacku wall-clock);
- endpoint akceptuje istniejący payload schema 2.

Udokumentowane natywne API LM Studio v1 udostępnia obecnie liczbę tokenów wejściowych i szybkość generowania, ale nie czas przetwarzania promptu. Benchmark zapisuje więc dostępne dane lokalnie i nie publikuje niekompletnego wyniku w rankingu 8K.

KoboldCpp, Jan i LocalAI udostępniają API zgodne z OpenAI, ale ta zgodność nie dowodzi, że odpowiedź zawiera rozszerzenie `timings` z llama.cpp. Jeśli testowana wersja lub backend nie zwraca tych pól, wynik zostaje zapisany lokalnie, a publikacja jest odrzucana. To zamierzone zachowanie; benchmark nie wylicza sztucznego prefill z TTFT ani całkowitego czasu żądania.

## Pliki wynikowe

Każdy przebieg tworzy katalog z datą i godziną, zawierający:

- `results.json` — pełny wynik i próbki z poszczególnych żądań;
- `submission.json` — zwarty payload schema 2 do publikacji na GitHubie;
- `report.md` — raport czytelny dla człowieka;
- `samples.csv` — pomiary poszczególnych żądań.

Wspólny plik `history.csv` jest uzupełniany w katalogu wynikowym. Raport zawiera identyfikację runtime/API oraz — jeśli podano — SHA-256 pliku modelu.

## Publikacja na GitHubie i Apps Script

Wersja 1.3.0 zachowuje **schema 2**, dotychczasowy endpoint i format tabeli w [Issue #1](https://github.com/FirstEverTech/Strata-AVX-Installer/issues/1). `Code_1.1.1.gs` nie wymaga zmian dla tego rozszerzenia: już teraz akceptuje schema 2, pola nazwy i wersji silnika oraz wyniki 8K mierzone zegarem silnika.

Apps Script nadal odrzuca wyniki oparte wyłącznie na wall-clock lub niekompletne zgłoszenia. Dodatkowe pola, takie jak `runtime_api` i `model_sha256`, są zapisywane w lokalnych plikach wynikowych; obecna publiczna tabela ich nie wyświetla.

## Interpretacja i ograniczenia

To porównanie całych środowisk runtime, a nie izolowany test ISA. Różne runtime'y mogą używać innych flag kompilatora, kerneli, kompilacji CUDA, szablonów rozmowy, polityk batchingu, implementacji cache i ustawień domyślnych. Lepszy wynik sam w sobie nie dowodzi, że jego przyczyną jest AVX lub AVX2.

Aby porównanie było miarodajne, należy utrzymać poniższe elementy bez zmian, o ile to możliwe, i zapisać każdą różnicę:

- dokładny plik GGUF i jego SHA-256;
- CPU, GPU, RAM, system operacyjny, sterownik i wersje CUDA/backendu;
- rozmiar kontekstu, offload GPU i liczbę wątków CPU;
- typy KV cache, Flash Attention, batch i micro-batch;
- chat template, tekst promptu, ustawienia sampling i tryb reasoning.

Ta sama wartość `--gpu-layers` nie oznacza równoważnego offloadu w różnych runtime'ach. Ta opcja jest wyłącznie metadanymi raportu.

## Dokumentacja API

- [Strata AVX Installer](https://github.com/FirstEverTech/Strata-AVX-Installer)
- [llama.cpp — API serwera i pola timing](https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md)
- [LM Studio REST API](https://lmstudio.ai/docs/developer/rest)
- [Ollama — pola timing API](https://github.com/ollama/ollama/blob/main/docs/api/usage.mdx)
- [KoboldCpp — przegląd API](https://koboldcpp.net/docs/api/overview/)
- [Jan — Local API Server](https://docs.jan.ai/desktop/api-server)
- [LocalAI — API i backendy GGUF](https://localai.io/docs/faq/)

---

*Autor: Marcin Grygiel / FirstEverTech*  
*Wersja benchmarku: 1.3.0 (18 grudnia 2026)*
