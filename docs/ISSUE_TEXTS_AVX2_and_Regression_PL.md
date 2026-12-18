# Teksty do publikacji

Dwa teksty: **A** to pełny protokół (przypięty issue w `Strata-AVX-Installer`; tam zbierane są wyniki). **B** to krótka, neutralna notka dla repozytorium upstream Strata (jako Discussion, nie issue). Elementy w `<nawiasach ostrych>` trzeba uzupełnić przed publikacją.

---

## A. Issue w FirstEverTech/Strata-AVX-Installer

**Tytuł:** Protokół testów: czy AVX2 ma znaczenie w lokalnej inferencji LLM? (+ szybki test regresji między wersjami Strata)

### Po co

Nie ma opublikowanego, powtarzalnego porównania builda Strata z floorem AVX z buildem AVX2 na tym samym CPU. Twierdzenia w obu kierunkach („AVX2 jest szybsze”, „AVX2 obniża taktowania CPU i jest wolniejsze”) nie zostały dotąd przetestowane dla lokalnej inferencji LLM. Ten issue definiuje krótki protokół, żeby wyniki z różnych maszyn były porównywalne. Hipotezy, sformułowane z góry:

- **H0:** brak różnicy między buildem AVX a AVX2.
- **H1:** build AVX2 jest szybszy.
- **H2:** build AVX jest szybszy (np. dlatego, że duże obciążenie AVX2 obniża taktowania CPU).

### Kto może pomóc

Każdy, kto ma CPU z **AVX2** (dowolny nowszy Intel lub AMD) i kartę NVIDIA. Około 1–2 godzin, głównie czekanie na pobieranie.

### Część 1: build AVX vs build AVX2

Oba buildy muszą pochodzić z **tego samego wydania Strata** i raportować **tę samą wersję engine**.

1. Zainstaluj **Strata AVX Installer** (buduje engine z `STRATA_ISA_FLOOR=avx`). Na CPU z AVX2 ostrzega, że oficjalna aplikacja może uruchomić model bezpośrednio; kontynuuj mimo to. Wersję Strata przypnij przez `<parametr instalatora lub krok wybierający wydanie>`.
2. Zainstaluj **oficjalne wydanie Strata o tym samym numerze wersji** z `https://github.com/Niko1221/Strata/releases`.
3. Użyj w obu **tego samego pliku GGUF**. Porównaj `Get-FileHash <plik> -Algorithm SHA256` dla obu kopii; hashe muszą być identyczne.
4. Ustaw w obu **to samo okno kontekstu** (dla porównywalności z istniejącymi wynikami: 131072 tokenów) i to samo ustawienie offloadu na GPU. Zapisz wartość offloadu; jest przekazywana do skryptu poniżej.
5. Uruchamiaj model w jednym buildzie naraz (nigdy w obu jednocześnie). Benchmark oczekuje serwera zgodnego z OpenAI pod `127.0.0.1:<port>`, wystawiającego `/v1/models`, `/props` i `/v1/chat/completions`. Domyślny port to 8080; jeśli build używa innego, podaj `--port`. Dla oficjalnej aplikacji: `<jak uruchomić model z włączonym lokalnym API i na jakim porcie>`.
6. Uruchom benchmark (tylko biblioteka standardowa, Python 3):

   ```
   python strata_benchmark.py --mode quick --no-publish --gpu-layers <wartość> --engine-version "<wersja Strata>-avx"
   ```

   a dla oficjalnego builda:

   ```
   python strata_benchmark.py --mode quick --no-publish --gpu-layers <wartość> --engine-version "<wersja Strata>-official"
   ```

   Do każdego przebiegu użyj tej samej wersji skryptu `<tag lub commit>`. Każdy wynik zapisuje `script_sha256`, więc różne wersje skryptu da się odróżnić. `--mode quick` uruchamia prompty 1K i 8K, po 2 zimne + 2 ciepłe przebiegi; prędkość dekodowania jest mierzona na 96 wygenerowanych tokenach, z własnych pomiarów czasu silnika.
7. Powtórz **A, B, A, B** (co najmniej 3 sesje na build), z kilkuminutową przerwą między przebiegami, tym samym planem zasilania Windows, bez innych ciężkich aplikacji i z tym samym sterownikiem GPU przez cały czas.
8. Sprawdź, czy linia `Engine:` w `report.md` pokazuje tę samą wersję Strata i engine dla obu buildów. Jeśli nie, para jest nieważna.

### Raport (wklej w komentarzu)

- Model CPU, liczba rdzeni, rozmiar / prędkość / liczba kanałów RAM, GPU, wersja sterownika, wersja Windows, plan zasilania
- Wersja Strata i wersja engine (linia `Engine:`) dla każdego builda
- SHA-256 pliku GGUF, okno kontekstu, wartość `--gpu-layers`
- Pełny `report.md` każdego przebiegu (`results.json` opcjonalnie)
- Opcjonalnie, ale cenne dla H2: taktowanie CPU i pobór mocy pakietu podczas przebiegu (np. log czujników HWiNFO), co najmniej dla jednego przebiegu A i jednego B

### Jak będą czytane wyniki

Dla każdej maszyny porównywana jest mediana dekodowania 8K i prefillu 8K builda AVX z buildem AVX2. Różnica się liczy tylko wtedy, gdy jest większa niż rozrzut między przebiegami tego samego builda (kolumny min–max w raporcie). Na systemie autora tylko z AVX pojedyncze przebiegi dekodowania 8K rozrzucają się od 114,4 do 123,5 t/s (Strata 0.2.33), więc małych różnic należy oczekiwać jako szumu.

### Znane ograniczenie Części 1

Oficjalne wydanie vs build z instalatora różnią się nie tylko ISA: instalator kompiluje lokalnie pod wykryte architektury CUDA z własnymi opcjami CMake (`STRATA_NATIVE_EXPERTS=ON`, `STRATA_Q6K_EXPERTS=ON`, `STRATA_GEOMETRY=q4_lite`). Opcje budowy oficjalnej paczki nie są tu udokumentowane. Część 1 odpowiada więc na pytanie praktyczne („która paczka jest szybsza na moim PC”), a nie na czyste pytanie o ISA.

### Część 2 (czysty test, opcjonalna)

Skompiluj ten sam commit Strata dwa razy z identycznymi opcjami CMake, zmieniając tylko `STRATA_ISA_FLOOR` (`avx` vs `<wartość oznaczająca AVX2, do potwierdzenia w CMake upstream>`). Uruchom benchmark z Części 1 na obu. To izoluje wpływ zestawu instrukcji.

### Część 3: szybki test regresji między wersjami Strata

Dla osób zgłaszających „po aktualizacji zwolniło”:

1. Utrzymaj stałe: model, okno kontekstu, sterownik GPU i `--gpu-layers`.
2. Dla każdej porównywanej wersji Strata uruchom `python strata_benchmark.py --mode quick --gpu-layers <wartość>` **trzy razy** (około 12 sekund na przebieg na systemie z RTX 4070 Ti).
3. Każdy przebieg dopisuje linię do `benchmark-results\history.csv` (data, wersja Strata, wersja engine, dekodowanie i prefill 8K, okno kontekstu, warstwy GPU). Aby je wyświetlić:

   ```
   Import-Csv "C:\AI\Strata-data\files\benchmark-results\history.csv" | Sort-Object date | Format-Table date, strata, engine_version, decode_tps_8k, prefill_tps_8k, context_window -AutoSize
   ```

4. Porównaj medianę trzech przebiegów dla każdej wersji. Wklej tabelę w tym issue razem z CPU, GPU, sterownikiem i SHA-256 modelu.

Regresja jest zgłaszana tylko wtedy, gdy różnica między wersjami przekracza rozrzut między trzema przebiegami jednej wersji.

---

## B. Krótka notka dla repozytorium upstream Strata (Discussion)

**Tytuł:** Benchmark społeczności: buildy AVX vs AVX2 i prędkość między wersjami Strata

Cześć, utrzymuję Strata AVX Installer, który buduje engine z `STRATA_ISA_FLOOR=avx` dla CPU bez AVX2. Chciałbym zebrać dane, które odpowiedzą na dwa pytania na prawdziwym sprzęcie:

1. Czy na CPU **z** AVX2 jest mierzalna różnica między buildem z floorem AVX a buildem AVX2 tego samego wydania Strata? Nie mam systemu z AVX2, żeby to sprawdzić sam, i nie zakładam żadnego z możliwych wyników.
2. Czy prędkość zmienia się między wersjami Strata na tej samej maszynie? W kilku wątkach pojawiają się spowolnienia po aktualizacjach, a nie ma wspólnego sposobu ich pomiaru.

Protokół (to samo wydanie i wersja engine, ten sam SHA-256 pliku GGUF, to samo okno kontekstu, skrypt benchmarku oparty tylko na bibliotece standardowej, czytający własne pomiary czasu silnika, 3 powtórzone przebiegi na konfigurację) jest tutaj: `<link do issue A>`. Wyniki zbierane są w `<link do issue z wynikami>`. Jeśli cokolwiek w protokole przedstawia błędnie działanie oficjalnej Strata (porty, endpointy API, opcje budowy), proszę o poprawkę, a zaktualizuję tekst.
