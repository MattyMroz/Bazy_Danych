# Projekt Big Data: plan wykonania (wersja prosta)

Pojęcia, mapa materiałów i opis danych: [NOTATKI.md](NOTATKI.md). Wymagania: [projekt.txt](projekt.txt).
Kod: prywatne repozytorium https://github.com/MattyMroz/ai4i-bigdata (Jakub `kubamaz` zaproszony z prawem zapisu).
Obrona: na zajęciach za tydzień (ok. 9.12.2026), bo na Teamsach później realnie najwyżej 4.

Zasada: najprościej, jak się da. Mało plików, kod po kolei od góry do dołu, komentarze po polsku, zero „architektury”.

## 1. Cel i tezy (wymaganie 1)

Cel: program, który na bieżąco ocenia, czy frezarka zaraz się zepsuje, i pokazuje to na stronie.

Tezy:

1. Moment obrotowy i zużycie narzędzia najmocniej wiążą się z awarią.
2. Proste cechy fizyczne (różnica temperatur, moc, zużycie × moment) poprawiają model.
3. Las losowy wypada lepiej niż regresja logistyczna, bo awarie powstają przez przekroczenie progów.
4. Produkty typu L psują się częściej niż M i H.

## 2. Jak to działa

```text
producer.py ──► Kafka (topic "odczyty") ──► stream.py (Spark + model) ──► Kafka (topic "predykcje") ──► app.py (FastAPI) ──► index.html
                     ▲                                                                                        │
                     └──────────────────────────── formularz „dodaj odczyt” na stronie ◄──────────────────────┘
analiza.ipynb: EDA i wykresy        train.py: Spark czyta CSV → zapis Parquet → 3 modele MLlib → zapis najlepszego
```

- `producer.py` co sekundę wysyła jeden wiersz z CSV do Kafki, jak czujnik frezarki.
- `stream.py` czyta odczyty, liczy ryzyko awarii zapisanym modelem i odsyła wynik do drugiego topicu.
- `app.py` czyta wyniki z Kafki i podaje je stronie; przyjmuje też odczyt wpisany ręcznie w formularzu.
- `index.html` pokazuje ostatnie odczyty, alerty awarii i wyniki modeli.

Generatora dużych danych nie robimy: prowadzący go nie wymaga, a ciągły strumień z `producer.py` plus formularz wystarczą do pokazania danych na żywo.

## 3. Struktura repozytorium

```text
ai4i-bigdata/
├── README.md          # po polsku: co to jest i jak uruchomić (3 komendy)
├── compose.yaml       # Kafka + nasz obraz: jupyter, stream, producer, app
├── Dockerfile         # Python + Java + PySpark (jeden obraz do wszystkiego)
├── pyproject.toml     # zależności (uv)
├── data/ai4i2020.csv
├── analiza.ipynb      # EDA: rozkłady, korelacje, wykresy, wnioski
├── train.py           # ETL do Parquet + trening i porównanie modeli + zapis modelu
├── producer.py        # czujnik: wiersze CSV → Kafka
├── stream.py          # Spark Streaming: Kafka → model → Kafka
├── app.py             # FastAPI: wyniki z Kafki → strona, formularz → Kafka
├── static/index.html  # strona (HTML + CSS + JS w jednym pliku)
└── docs/              # sprawozdanie (Word → PDF) i slajdy HTML
```

## 4. Etapy i nakład pracy

| Krok | Wynik | Jak sprawdzamy | Czas |
|---|---|---|---|
| 1. Docker + Kafka | `compose up` stawia Kafkę i nasz obraz | wiadomość testowa przechodzi przez topic | pół dnia |
| 2. Analiza i modele | `analiza.ipynb`, `train.py`, zapisany model, wykresy | tabela wyników 3 modeli (F1 i recall awarii) | 1 dzień |
| 3. Strumień | `producer.py`, `stream.py` | odczyt z awarią daje alert w topicu „predykcje” | 1 dzień |
| 4. Strona | `app.py`, `index.html` | alerty pojawiają się na stronie na żywo | 1 dzień |
| 5. Sprawozdanie + slajdy | Word → PDF, slajdy HTML | każde wymaganie z `projekt.txt` ma swój rozdział | 1-1,5 dnia |
| 6. Próba | uruchomienie od zera na laptopie | demo działa bez internetu | 1-2 godziny |

Razem 4-5 dni, mieści się w tygodniu do obrony. Najtrudniejsze: połączenie Sparka z Kafką (wersje pakietów) i przeniesienie na laptop. Docker rozwiązuje oba, bo obraz jest ten sam na każdym komputerze.

## 5. Konta i narzędzia

- GitHub: repozytorium gotowe, Jakub zaproszony.
- Docker Desktop: jest na komputerze; na laptopie i u Jakuba trzeba go zainstalować. Nic więcej: Java, Spark i Kafka siedzą w kontenerach.
- Konta Spark nie ma: Spark to biblioteka. Databricks, Azure i Colab nie są potrzebne.
- Edytor: VS Code (wymaganie wymienia PyCharm, ale to zwykły projekt Pythona, otwiera go każde IDE).

## 6. Oddanie

- Obrona na zajęciach za tydzień; oddajemy sprawozdanie i link do repozytorium w Moodle (link w [projekt.txt](projekt.txt)).
