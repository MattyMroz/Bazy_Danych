---
kind: session
status: ready-to-resume
updated: 2026-12-02T22:35:46Z
transcript: C:/Users/MattyMroz/.claude/projects/c--Users-MattyMroz-Desktop-PROJECTS-Bazy-Danych/d250af30-4381-4d1d-ac0a-8b5da2754b0c.jsonl
---

# Punkt wznowienia: projekt Big Data AI4I 2020 (predykcja awarii frezarek)

## Cel

Projekt zaliczeniowy z Big Data (Grupa 4: Mateusz Mróz 251190, Jakub Wójcik 251248, temat „Predykcja awarii maszyn przemysłowych (frezarki)”). Obrona na zajęciach około 9.12.2026; oddanie w Moodle: sprawozdanie i link do repozytorium. Wymagania prowadzącego: Spark + MLlib/Streaming, Kafka współpracująca z back-endem i front-endem, Jupyter, sprawozdanie ze źródłami (`BIGDATA/PROJEKT/projekt.txt`). Zasada: „jak najbardziej prosto”, każda czynność jako scenariusz z obsługą błędów, żeby dało się obronić.

Pierwsza wersja całości jest zrobiona, sprawdzona i wypchnięta. Dalej: przegląd z użytkownikiem, poprawki po jego uwagach i po zajęciach, próba na laptopie, wejście na main.

## Skille do wczytania

1. `workflow` (behawioralny): prowadzenie pracy od uwag użytkownika do wyniku.
2. `coding` (dziedzinowy): przy każdej zmianie kodu w `ai4i-bigdata`.
3. `review` (dziedzinowy): przed wejściem na main, niezależna recenzja na Opusie (reguła użytkownika z CLAUDE.md).
4. `miodkuj` (dziedzinowy): przy poprawkach sprawozdania i slajdów (proza po polsku dla prowadzącego).

## Czytaj przy wznowieniu

### Kontekst startowy poprzednika

1. `BIGDATA/PROJEKT/PLAN.md` (REQUIRED, 234 linie): uzgodniony plan: wymagania biznesowe, tezy, wybór modelu, scenariusze poprawne i błędne, pytania z obrony z odpowiedziami. Pisany do słuchania (bez tabel).
2. `BIGDATA/PROJEKT/projekt.txt` (REQUIRED): wymagania prowadzącego, linki WIKAMP (kurs, tematy, oddanie).
3. `BIGDATA/PROJEKT/NOTATKI.md` (ON DEMAND przy sprawozdaniu i obronie, 131 linii): pojęcia z odnośnikami do wykładów, mapa labów, pełny opis zbioru.
4. `BIGDATA/PROJEKT/ai4i-bigdata/README.md` (REQUIRED): jak uruchomić system i scenariusze.

### Wytworzone w sesji

Repozytorium `Bazy_Danych` (publiczne), gałąź `docs/session-log-nosql`, wypchnięta:
- `92ae7af` dane `BIGDATA/PROJEKT/data/ai4i2020.csv` i aktualny opis projektu; `f9d127e`, `91ca3c8`, `101f4f4`, `979d957`, `38de20b` notatki i plan;
- `.gitignore`: ignoruje `BIGDATA/PROJEKT/ai4i-bigdata/` i `BIGDATA/PROJEKT/ref/` (klony z własną historią);
- `BIGDATA/PROJEKT/ref/ML` (lokalny klon `MattyMroz/ML`, ignorowany): wzór metodyki ML.

Repozytorium `MattyMroz/ai4i-bigdata` (prywatne, Jakub `kubamaz` zaproszony z prawem zapisu), klon w `BIGDATA/PROJEKT/ai4i-bigdata`, gałąź `feat/first-version`, wypchnięta, bez PR:
- `616d49e` system: `Dockerfile`, `compose.yaml`, `pyproject.toml`, `uv.lock`, `reguly.py`, `producer.py`, `train.py`, `stream.py`, `app.py`, `static/index.html`, `tests/`;
- `bc04c4a` `analiza.ipynb` (wykonany), `results/*.png`, `results/wyniki.json`, README, `.gitattributes`;
- `0d74bf5` strona: czas lokalny, przewijana lista alarmów, `results/strona.png`;
- `89fbfdb` `docs/Sprawozdanie_AI4I.docx` i `.pdf` (19 stron, pierwsza wersja);
- `c14fbed` `docs/prezentacja.html` (9 slajdów, strzałki, `#N` otwiera slajd N).

Narzędzia jednorazowe poza repo (scratchpad sesji, mogą zniknąć): `.../scratchpad/exp/zbuduj_raport.py` (python-docx, buduje sprawozdanie z `results/wyniki.json`), `.../scratchpad/exp/zbuduj_notatnik.py`. Sprawozdanie dalej poprawia się w Wordzie, nie generatorem.

## Głos użytkownika

- 2026-12-01: „Byku, mamy zrobić to jak najbardziej prosto. Naprawdę.”; skutek: mało plików, kod od góry do dołu, komentarze po polsku.
- 2026-12-01: „Ja to wszystko słucham jako audiobook, co nie? Więc kurwa, jak robisz jakieś tabelki, co nie, to wszystko psuje całe plany.”; skutek: dokumenty dla niego (plan, notatki, odpowiedzi) prozą, bez tabel i rysunków; zapisane w pamięci `notes-for-listening`. Sprawozdanie dla prowadzącego może mieć tabele.
- 2026-12-01: „Teoretycznie zwykły by Word by wystarczył.”; skutek: sprawozdanie w Wordzie, PDF z Worda, nie LaTeX.
- 2026-12-01: „do tego repozytorium, które tam jest, nie wysyłasz plików tego, co tutaj tworzymy, czyli plan, notatki i tak dalej, to zostaje w tym repozytorium. Tam tylko jest kod, który jest, wiesz, poprawny, tak, i do oceny.”; skutek: `ai4i-bigdata` = kod, README, sprawozdanie, slajdy; plan i notatki tylko w `Bazy_Danych`.
- 2026-12-01: „mamy obronić to, że jakieś błędy będą, tak. I czy wymyśl takich błędów parę, tak, albo scenariuszy, czyli scenariusze poprawne, scenariusze błędne”; skutek: rozdziały 6-9 planu, kod obsługuje scenariusze błędne.
- 2026-12-01: „docstringi po polsku mogą być.”
- 2026-12-01: „Może zrobić pierwszą wersję i zrobić to do końca. Zobaczymy, jak to wygląda.”; wykonane.
- 2026-12-01 (ostatnie): „Zatrzymaj wszystko, rób save session i dokończymy to kiedyś indziej. Wypchnij to wszystko, co nie było możliwe, że ja to sobie też jutro na zajęciach będę patrzył i tutaj działał z tobą, więc zobaczymy, żeby to wszystko też na zajęciach jutro działało.”; wykonane: kontenery zatrzymane, obie gałęzie wypchnięte.
- 2026-12-02: użytkownik dodał `BIGDATA/PROJEKT/pytania.md` (spodziewane pytania prowadzącego) i `BIGDATA/PROJEKT/odpowiedzi.md` (commity `5add069`, `0232edf`) i powiedział: „On ogólnie będzie pytał od wszystkiego w górę, co nie? Czyli skąd jest dataset, jak wygląda ten dataset, co ten dataset robi, jakie ma zależności, jakie był tam zrobiony model, który ten robi, dlaczego taki model, dlaczego klasyfikacja, dlaczego na przykład nie ten, jakie są rzeczy tam robione i tak dalej. Tezy nikogo nie obchodzą moim zdaniem, lecz decyzje, które podjęliśmy i na jakiej podstawie podjęliśmy decyzje”; skutek: przy następnej pracy rozbudować `odpowiedzi.md` i sprawozdanie o decyzje z uzasadnieniem (zamiast akcentu na tezach), „porządnie, powiedzmy. W miarę”; tym razem tylko informacja: „nie rób tam nic jakoś super do tego”.
- 2026-12-02: użytkownik szukał wyników na GitHubie na `main` i ich nie znalazł; wszystko leży na gałęziach (`ai4i-bigdata`: `feat/first-version`, `Bazy_Danych`: `docs/session-log-nosql`). Pytanie „czy przy następnej pracy scalić obie gałęzie na main” zadane 2026-12-02, bez odpowiedzi; bez słowa „scal” nic nie wchodzi na main.
- Otwarte decyzje (bez odpowiedzi): czy zmienić sposób wyboru progu alarmu (teraz: najwyższa precyzja przy czułości ≥ 80%, daje 38 fałszywych alarmów); czy podpiąć style użytkownika do strony i slajdów („Ja ci zapewnię te style spokojnie”); jak dzielą pracę z Jakubem.

## Stan repo / środowiska

- `Bazy_Danych`: gałąź `docs/session-log-nosql`, czysto, wypchnięta (bez PR); ostatnie commity to ten zapis sesji (pierwszy: `cc71118`). Ta gałąź niesie też wcześniejszy commit `6c8a8cd` z innej pracy (NoSQL).
- `ai4i-bigdata`: gałąź `feat/first-version`, HEAD `c14fbed`, czysto, wypchnięta, bez PR, `main` ma tylko commit startowy `33e53a4`. Repo nie ma `AGENTS.md`, hooków ani CI.
- Kopie robocze: brak dodatkowych.
- Docker: obraz `ai4i-bigdata:latest` (5,3 GB) zbudowany lokalnie; `apache/kafka:4.4.0` pobrany; kontenery zatrzymane (`docker compose down`). Lokalnie są `models/`, `lake/`, `checkpoints/` (ignorowane), więc `docker compose up` ruszy bez ponownego treningu.
- `C:\BigData` (Java 21, PySpark 4.3.0 z labów) przeniesione do Kosza na prośbę użytkownika.

## Stan pracy

- DONE: dane i opis, plan, notatki, repo i zaproszenie Jakuba, system (Docker, Kafka KRaft, Spark Streaming, model MLlib, FastAPI, strona), testy, notatnik, README, sprawozdanie v1 (docx + pdf), slajdy v1, wypchnięcie.
- NOT STARTED: próba na laptopie od zera, otwarcie w PyCharmie, style użytkownika, próbna obrona, aktualizacja `PLAN.md` o różnice wersji (niżej), PR i wejście na main w `ai4i-bigdata` (`ship.py merge` wymaga CI, którego repo nie ma; do ustalenia), zgłoszenie gotowości prowadzącemu e-mailem, oddanie w Moodle.

## Decyzje

- Docker zamiast lokalnej instalacji (użytkownik: „zrobimy to na Dockerze”), Jupyter lokalnie, FastAPI + zwykły HTML, mały generator jako tryb `producer.py`, Word, slajdy HTML.
- Różnice wersji względem `PLAN.md`: obraz budujemy `docker build -t ai4i-bigdata .` (bo `docker compose build` odmawia: bake chce `--allow=fs.read`); dodana usługa `topiki` zakładająca 3 topiki przed startem (bez niej Spark padał na UnknownTopicOrPartition); duplikaty odrzuca back-end po `id` (nie strona); okna minutowe po czasie przyjęcia przez Kafkę (`timestamp`), nie po czasie producenta; czujnik działa jako wątek w `app.py` (sterowany przyciskami), `producer.py` działa też z linii poleceń.
- Wersje przypięte: PySpark 4.3.0 + `spark-sql-kafka-0-10_2.13:4.3.0` (pobierany przy budowie obrazu do `/opt/ivy`), Kafka 4.4.0, kafka-python 3.0.13 (nie ma w nim `NoBrokersAvailable`, łapiemy `KafkaError`), FastAPI 0.165.0, Python 3.12, `pandas<3`.
- Model: waga awarii = liczba zdrowych na awarię (~28), wybór po PR-AUC na walidacji, zwycięzca las losowy 100 drzew głębokość 10.

## Weryfikacja

- `docker compose run --rm train` -> 36 s; PR-AUC walidacja: LR 0,4233, drzewo 0,6965, las 100/10 0,8120; próg 0,210; test: model 49/56 wykrytych, 38 fałszywych (czułość 87,5%, precyzja 56,3%), „zawsze brak” 0/56, trzy reguły 48/56 i 0 fałszywych; teza 2: 0,812 z cechami vs 0,689 bez (`results/wyniki.json`).
- `docker compose run --rm --no-deps -e PYTHONPATH=/app app python -m pytest tests` -> 12 passed.
- `docker compose exec app python tests/scenariusz_awarii.py` -> 3x OK (przegrzanie, moc, przeciążenie), alarm po ~2,0 s.
- Ręcznie: błędny odczyt -> 422 z błędami po polsku; śmieci przez `kafka-console-producer` -> 2 odrzucone w podsumowaniu; `docker compose stop kafka` -> 503 „Kafka niedostępna”, po `start` strumień działa bez restartu; obroty 3500 -> „poza zakresem”, p=0,19; Stop czujnika -> zatrzymany po 16 odczytach; `stream.py` bez modelu -> „Brak modelu w models/model. Uruchom najpierw: docker compose run --rm train”, kod 1.
- Reguły HDF/PWF/OSF zgodne z etykietami w 100% wierszy (test); same reguły: 287/339 awarii, 0 fałszywych.
- Adresy źródeł w sprawozdaniu -> HTTP 200; DOI zbioru 10.24432/C5HS5C i artykułu 10.1109/AI4I49448.2020.00023 potwierdzone na stronie UCI.
- Nie uruchomiono: nic na laptopie ani u Jakuba; budowa obrazu na czystej maszynie (wymaga internetu, kilka GB).

## Założenia i niewiadome

- Data obrony „za tydzień na zajęciach” pochodzi od użytkownika; WIKAMP mówi o Lab 9-10 (Grupa 3 broniła 2.12.2026).
- Koszt 10:1 i cel 80%/80% to założenia, nazwane tak w sprawozdaniu.
- Wynik testu zależy od podziału (w eksperymencie z innym podziałem czułość 0,62-0,73); tylko jeden podział w kodzie.

## Ślepe uliczki

- `docker compose build`: odmowa bake („additional privileges requested: pass --allow=fs.read=Dockerfile”); używać `docker build`.
- Ścieżki w `docker compose run ... python /exp/x.py` w Git Bash przerabiane na ścieżki Windows: dodać `MSYS_NO_PATHCONV=1`.
- Inne wagi awarii (1, 5) i GBT: nie lepsze od lasu z wagą 28 (eksperyment w sesji); nie wracać bez nowego pomysłu.
- Write na istniejący plik blokuje hook: zmieniać przez Edit.

## Reguły i zakazy, które muszą przetrwać

- Plan i notatki nie trafiają do `ai4i-bigdata`.
- Dokumenty dla użytkownika bez tabel i rysunków.
- Prosto: piszemy tylko kod, który ma swój scenariusz.
- Każdą liczbę w sprawozdaniu brać z faktycznego uruchomienia.

## Następny krok

1. [REKOMENDACJA] Na zajęciach (jutro) albo na laptopie: `git clone` `ai4i-bigdata`, `git switch feat/first-version`, `docker build -t ai4i-bigdata .`, `docker compose run --rm train`, `docker compose up`, strona `http://localhost:8000`; warunek: scenariusz `tests/scenariusz_awarii.py` daje 3x OK. Wymaga Docker Desktop i internetu przy budowie.
2. Zebrać uwagi użytkownika po zajęciach i po lekturze sprawozdania; rozstrzygnąć próg alarmu i style.
3. Zaktualizować `PLAN.md` o różnice wersji (sekcja „Decyzje” wyżej).
4. Przed wejściem na main: niezależna recenzja (Opus), potem PR w `ai4i-bigdata`; ustalić z użytkownikiem drogę scalenia, bo repo nie ma CI ani hooków ze standardu.
