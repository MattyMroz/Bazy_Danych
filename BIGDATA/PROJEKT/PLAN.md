# Projekt Big Data: plan wykonania (wersja robocza do uzgodnienia)

Pojęcia, mapa materiałów i opis danych: [NOTATKI.md](NOTATKI.md). Wymagania: [projekt.txt](projekt.txt).
Decyzje oznaczone **[do decyzji]** czekają na odpowiedź; reszta wynika z wymagań.

## 1. Cel i tezy (wymaganie 1)

Cel: system, który w czasie rzeczywistym ocenia ryzyko awarii frezarki na podstawie odczytów czujników i pokazuje alerty operatorowi, zanim maszyna stanie.

Tezy do sprawdzenia na danych:
1. Moment obrotowy i zużycie narzędzia najsilniej wiążą się z awarią.
2. Cechy fizyczne (różnica temperatur, moc, zużycie × moment) poprawiają PR-AUC względem samych odczytów.
3. Modele drzewiaste (RF, GBT) biją regresję logistyczną, bo awarie powstają przez progi.
4. Produkty typu L psują się częściej niż M i H.
5. Model w strumieniu Kafka → Spark wykrywa awarię z opóźnieniem kilku sekund od odczytu.

## 2. Architektura

```text
symulator (Python) ──► Kafka: machine-readings ──► Spark Structured Streaming ──► Kafka: failure-predictions ──► back-end (FastAPI) ──► front-end (HTML/JS)
        ▲                                             │  model MLlib (PipelineModel)                                │
        └──────── formularz „dodaj odczyt” ◄──────────┼─────────────────────────────────────────────── POST /readings ◄┘
                                                      └──► Parquet: historia predykcji + agregaty w oknach 1 min
notebook Jupyter: EDA → ETL (CSV → Parquet bronze/silver/gold) → trening i porównanie modeli → zapis najlepszego modelu
```

- Symulator: odtwarza wiersze CSV w zadanym tempie albo generuje nowe odczyty z reguł UCI (ziarno losowania, tempo, udział awarii jako parametry).
- Spark: wspólny moduł cech dla treningu i strumienia, żeby model w strumieniu dostawał te same kolumny co w treningu.
- Back-end: `POST /readings` (nowy odczyt do Kafki), `GET /stream` (Server-Sent Events z topicu predykcji), `GET /metrics` (wyniki modeli z treningu), `POST /simulator` (start, stop, tempo).
- Front-end: jedna strona: wykresy odczytów na żywo, lista alertów z rodzajem przewidywanej awarii, tabela porównania modeli, formularz odczytu, przyciski symulatora.

## 3. Struktura repozytorium

```text
ai4i-bigdata/
├── AGENTS.md                  # jak uruchomić, mapa, pułapki
├── README.md                  # opis, „Reprodukowalność”, źródła danych z licencją
├── pyproject.toml, uv.lock, .python-version
├── compose.yaml               # kafka, jupyter, stream, simulator, api
├── docker/Dockerfile          # Python + JDK 21 + uv + PySpark (jeden obraz dla wszystkich usług)
├── data/
│   ├── raw/ai4i2020.csv       # oryginał z UCI
│   └── lake/                  # bronze/silver/gold w Parquet (generowane, poza gitem)
├── notebooks/
│   ├── 01_eda.ipynb           # opis zmiennych, rozkłady, korelacje, wnioski
│   ├── 02_etl.ipynb           # Spark: CSV → Parquet, cechy, ORC, porównanie formatów
│   └── 03_modele.ipynb        # baseline, LR/DT/RF/GBT, CrossValidator, próg, ważność cech, test
├── src/ai4i/
│   ├── config.py              # ścieżki, nazwy topiców, lista cech, RANDOM_STATE
│   ├── schema.py              # StructType odczytu (wspólny)
│   ├── features.py            # różnica temperatur, moc, zużycie × moment (wspólne dla treningu i strumienia)
│   ├── etl.py                 # job ETL (to samo co notebook 02, do uruchomienia z linii poleceń)
│   ├── train.py               # trening, porównanie, zapis models/ i results/metrics.json
│   ├── generator.py           # syntetyczne odczyty według reguł UCI
│   ├── simulator.py           # producent Kafki
│   ├── stream.py              # Kafka → model → Kafka + Parquet
│   └── api/
│       ├── main.py            # FastAPI
│       └── static/            # index.html, app.js, style.css
├── models/                    # zapisany PipelineModel (poza gitem albo jeden najlepszy)
├── results/                   # metrics.csv, wykresy PNG do raportu
├── tests/                     # cechy, generator (reguły), schemat
└── docs/
    ├── raport/                # LaTeX według ROBD_ORACLE/Projekt_v8
    └── prezentacja/           # slajdy HTML albo PDF
```

## 4. Etapy i nakład pracy

| Etap | Wynik | Sprawdzenie | Czas |
|---|---|---|---|
| 0. Szkielet | repo, uv, Dockerfile, compose, Kafka działa | wiadomość testowa przechodzi przez topic | 0,5 dnia |
| 1. EDA + ETL | notebooki 01 i 02, Parquet bronze/silver/gold | liczby wierszy i schemat po każdym kroku | 1 dzień |
| 2. Modele | notebook 03, `train.py`, `metrics.json`, zapisany model | CV ± std, wynik na teście, macierz pomyłek | 1 dzień |
| 3. Strumień | generator, symulator, `stream.py`, agregaty w oknach | odczyt z awarią HDF daje alert w topicu predykcji | 1 dzień |
| 4. Back-end i front-end | FastAPI + strona | `compose up`, strona pokazuje alerty na żywo, formularz działa | 1-1,5 dnia |
| 5. Sprawozdanie | PDF z LaTeX, wymagania 1-4, źródła | każde wymaganie z `projekt.txt` ma swoją sekcję | 1,5-2 dni |
| 6. Prezentacja i próba | slajdy, demo, powtórka pojęć | próbne demo od zera na drugim komputerze | 0,5 dnia |

Razem około 7 dni pracy jednej osoby. Kod piszę ja, a Wy sprawdzacie wynik i uczycie się go do obrony, więc realnie 4-5 dni skupionej pracy w kalendarzu. Trudność średnia. Najwięcej ryzyka niesie integracja Kafka ↔ Spark (wersje pakietów) i demo na żywo na cudzym komputerze, dlatego Docker i próba w etapie 6.

## 5. Konta i narzędzia

- GitHub: nowe repozytorium, Jakub (`kubamaz`) jako współpracownik.
- Docker Desktop: jest (29.8). Jakub też musi go mieć.
- Konto Spark nie istnieje: Spark to biblioteka, działa lokalnie albo w kontenerze. Databricks i Azure są opcjonalne, nie potrzebujemy ich.
- Google (Colab): tylko gdyby wstępna EDA miała być w Colabie.
- Edytor: VS Code. Wymaganie wymienia PyCharm, ale projekt jest zwykłym projektem uv, który otwiera każde IDE.

## 6. Harmonogram oddania

- Zadanie w Moodle zamyka się około 27.02.2027. Na 5 trzeba oddać przed sesją.
- Prezentacja: e-mail do prowadzącego z prośbą o termin na Teamsach (kolejność według zgłoszeń).
- Oddajemy: sprawozdanie i dostęp do kodu (link do repozytorium).
