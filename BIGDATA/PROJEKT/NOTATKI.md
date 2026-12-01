# Projekt Big Data: notatki i mapa materiałów

Temat: predykcja awarii frezarek na zbiorze AI4I 2020 (Grupa 4: Mateusz Mróz, Jakub Wójcik).
Wymagania prowadzącego: [projekt.txt](projekt.txt). Plan wykonania: [PLAN.md](PLAN.md).

Ścieżki są względne do `BIGDATA/`. `N.md:x` to linia x w `Wykład/Notatki_BigData.md`.

## 1. O co chodzi w projekcie (w 5 zdaniach)

1. Frezarka co chwilę wysyła odczyt czujników (temperatury, obroty, moment, zużycie narzędzia).
2. **Kafka** przyjmuje te odczyty jak poczta: producent wrzuca wiadomości do „skrzynki” (topic), a kto chce, ten je czyta.
3. **Spark** czyta strumień z Kafki, liczy cechy i przepuszcza je przez model wytrenowany w **MLlib**. Wynik (ryzyko awarii) odsyła do drugiego topicu.
4. **Back-end** (np. FastAPI) czyta topic z wynikami i podaje je **front-endowi** (strona HTML z wykresami i alertami). Back-end przyjmuje też nowe odczyty z formularza i wysyła je do Kafki.
5. Obok tego **notatnik Jupyter** pokazuje analizę danych (EDA), ETL do Parquet i porównanie modeli, a **sprawozdanie** opisuje całość ze źródłami.

## 2. Pojęcia (do sprawozdania i obrony)

| Pojęcie | Jednym zdaniem | Gdzie w materiałach |
|---|---|---|
| Hadoop | Platforma do rozproszonego przechowywania i przetwarzania dużych danych na klastrze zwykłych maszyn | `N.md:254-278` (Wykład_1 s. 39-42) |
| HDFS | Rozproszony system plików: bloki po 128 MB, 3 repliki na DataNode'ach, metadane trzyma NameNode | `N.md:362-416` (Wykład_1 s. 72-86), komendy: `Lab1/Lab01.txt:57-101` |
| YARN | Zarządca zasobów klastra (CPU, RAM) dla różnych silników | `N.md:286-298` |
| MapReduce | Przetwarzanie wsadowe Map → Reduce z zapisem wyników pośrednich na dysk, stąd wolniejsze niż Spark | `N.md:291`, `Wykład/Sciaga.md:13` |
| Spark | Silnik obliczeń rozproszonych w pamięci: Core (RDD), SQL (DataFrame), Streaming, MLlib, GraphX | `N.md:36` |
| RDD | Niezmienny, rozproszony zbiór obiektów w partycjach, odtwarzany z historii przekształceń (lineage) | `Lab2/Spark_TRANSFORMATIONS AND ACTIONS.pdf` s. 4, `N.md:1381-1394` |
| DataFrame | Rozproszona tabela ze schematem; zapytania optymalizuje Catalyst; na nim pracuje MLlib | `N.md:1387-1400` |
| Transformacja / akcja | Transformacja (`filter`, `select`) tylko dopisuje krok do planu, akcja (`count`, `write`) uruchamia liczenie | `Spark_TRANSFORMATIONS AND ACTIONS.pdf` s. 6+, `N.md:1605` |
| Lazy evaluation, DAG | Spark zbiera transformacje w graf (DAG) i liczy go dopiero przy akcji, optymalizując całość | `Lab2/Colab_and_PySpark.ipynb` [9]; DAG przy Tez: `N.md:1216-1228` |
| Kafka | Rozproszony system publish/subscribe, który trwale przechowuje strumień zdarzeń | `N.md:3094-3106` (Wykład_4 s. 6-7) |
| Broker | Jeden serwer Kafki; kilka tworzy klaster | `N.md:3069`, `:3122-3132` |
| Topic | Nazwany kanał wiadomości jednego rodzaju | `N.md:3064-3074` |
| Partycja | Uporządkowany log dopisywany na końcu, część topicu; daje równoległość | `N.md:3053-3062`, `:3108-3120` |
| Producer / consumer | Producent publikuje do topicu, konsument go subskrybuje i czyta od swojej pozycji | `N.md:3021-3036`, kod `N.md:3437-3485` |
| Offset | Numer pozycji w partycji, w której konsument skończył czytać | `N.md:3087-3092` |
| ZooKeeper / KRaft | Wykład opisuje ZooKeepera; Kafka 4.x działa bez niego, w trybie KRaft | `N.md:3076-3085`, `Lab5/Lab3_Kafka4.x.pdf` s. 3-5 |
| Structured Streaming | Strumień jako tabela, do której ciągle dopisują się wiersze; mikropaczki, okna, watermark, checkpoint | `N.md:3156-3170`, `:3296-3424` |
| Okno, watermark | Agregacja po czasie zdarzenia; watermark mówi, jak długo czekać na spóźnione dane | `Lab5/3_sliding_window.py`, `Lab5/5_watermark.py:1-22` |
| Pipeline MLlib | Łańcuch etapów (Transformer, Estimator), np. StringIndexer → VectorAssembler → klasyfikator | `N.md:1736-1771`, `Lab6/ml_3.py:13-36` |
| CrossValidator | Strojenie hiperparametrów walidacją krzyżową na siatce `ParamGridBuilder` | `Wykład/Wykład_2.pdf` s. 71, `N.md:2258-2333` |

Do powtórki przed obroną: `quiz/index.html` (251 pytań, moduł „Kafka i Spark Streaming” ma 78), `Wykład/Test_BigData_1.md` (40 pytań z kluczem).
Uwaga: cudzy tutorial w `Lab2/Colab_and_PySpark.ipynb` [9] myli się w dwóch miejscach: GraphX to obliczenia na grafach, nie wizualizacja, a PySpark nie zamienia kodu na MapReduce.

## 3. Co już jest z labów i co z tego bierzemy

| Lab | Temat | Stan | Co bierzemy do projektu |
|---|---|---|---|
| 1 | HDFS na sandboxie | komendy zrobione | tylko teoria HDFS |
| 2 | Spark w Colab, DataFrame, SQL | zrobiony | okna `row_number` [227], Spark SQL |
| 3 | Spark + MongoDB + PostgreSQL | zrobiony, jest raport | zapis JDBC [11], `spark.jars.packages` w builderze [4] |
| 4 | Spark lokalnie, ETL, Parquet/ORC | zrobiony, oddany | **cały wzór ETL**: czyszczenie [29], `partitionBy` + Parquet [42], ORC [43], porównanie rozmiarów [44], wykresy [18] |
| 5 | Kafka 4.x + Structured Streaming | kod kompletny, brak dowodu uruchomienia | **odczyt Kafki** `_common.py:5-30`, **okna** `3_`, `4_`, `5_`, **zapis do topicu** `6_srednia_do_topicSR.py:15-29` |
| 6 | MLlib + Kafka (litery) | kod kompletny | **szkielet całego toru**: trening i zapis `ml_3.py`, metryki `ml_4.py`, producent `ml_5.py:12-28`, predykcja w strumieniu `ml_6.py:14-46`, schemat w osobnym module `letter_schema.py` |
| 7 | ALS, rekomendacje | kod kompletny | nic (inny typ zadania) |

Labów front-endu i back-endu nie było: tę część robimy od zera.

## 4. Środowisko i pułapki

- Na tym komputerze: `C:\BigData\jdk21` (Java 21.0.13), `C:\BigData\venv` (PySpark 4.3.0), `C:\BigData\winutils`. Java **nie jest w PATH**. Kafki lokalnie nie ma (`C:\kafka4.4` nie istnieje). Jest Docker 29.8 (20 rdzeni, 16 GB).
- Kafka 4.x wymaga Javy 17+ i działa w trybie KRaft (`Lab5/KafkaSetUp.txt:65-112`).
- Pakiet Kafki dla Sparka musi mieć wersję Sparka i Scalę 2.13: `org.apache.spark:spark-sql-kafka-0-10_2.13:<spark.version>`. Wersje z PDF prowadzącego (`_2.12:3.2.0`) nie działają ze Sparkiem 4.
- „MLlib error” (`Lab6/BigData_MLLib_error.pdf`): `No module named 'distutils'` na Pythonie 3.12+, naprawa: `setuptools` w zależnościach.
- Windows: `HADOOP_HOME` na katalog nad `bin` z `winutils.exe`, ścieżki bez spacji. W Dockerze ten problem znika.
- Spark 4 ma domyślnie tryb ANSI: dzielenie przez zero rzuca wyjątek, stąd `try_divide`.
- Każde zapytanie strumieniowe potrzebuje własnego katalogu checkpointu.
- Jedna wersja PySparka w całym projekcie: obejście `pruneTree` z `Lab6/ml_3.py` wzięło się z rozjazdu wersji 4.3.0 i 4.2.1.
- Model z `Lab6/model/` jest niekompletny na dysku (brak plików parquet), nie da się go wczytać.

## 5. Zbiór danych AI4I 2020

**Źródło:** UCI Machine Learning Repository, id 601, licencja CC BY 4.0, https://archive.ics.uci.edu/dataset/601/ai4i+2020+predictive+maintenance+dataset. Autor: Stephan Matzka (HTW Berlin), artykuł „Explainable Artificial Intelligence for Predictive Maintenance Applications” (AI4I 2020, IEEE). Kopia: [data/ai4i2020.csv](data/ai4i2020.csv).

**Charakter (wymaganie 2b):** dane **syntetyczne**, czyli wtórne, wygenerowane tak, żeby odwzorować prawdziwe frezowanie. Rejestracja jednorazowa (10 000 punktów pomiarowych), bez znacznika czasu. W projekcie zamieniamy ją w strumień: symulator odtwarza wiersze przez Kafkę jak ciągłą rejestrację zdarzeń.

**Struktura:** CSV, 10 000 wierszy, 14 kolumn, 0 braków, 0 duplikatów.

| Kolumna | Typ | Rola | Zakres / wartości |
|---|---|---|---|
| UDI | int | identyfikator wiersza | 1-10000, **nie jest cechą** |
| Product ID | tekst | identyfikator produktu (litera = typ) | 10 000 unikalnych, **nie jest cechą** |
| Type | kategoria | jakość produktu | L 6000 (60%), M 2997 (30%), H 1003 (10%) |
| Air temperature [K] | float | cecha | 295,3-304,5, średnia 300,0 |
| Process temperature [K] | float | cecha | 305,7-313,8, średnia 310,0 |
| Rotational speed [rpm] | int | cecha | 1168-2886, średnia 1539 |
| Torque [Nm] | float | cecha | 3,8-76,6, średnia 40,0 |
| Tool wear [min] | int | cecha | 0-253, średnia 108 |
| Machine failure | 0/1 | **etykieta** | 339 awarii = **3,39%** |
| TWF, HDF, PWF, OSF, RNF | 0/1 | rodzaj awarii | 46, 115, 95, 98, 19; **wyciek etykiety, nie są cechami** |

**Rodzaje awarii i reguły generowania** (z opisu UCI; HDF, PWF i OSF sprawdzone na danych, zgodność 100%):

| Rodzaj | Reguła | Sprawdzenie na danych |
|---|---|---|
| TWF, zużycie narzędzia | narzędzie wymieniane albo psuje się w losowym momencie przy zużyciu 200-240 min | 43 z 46 w oknie 200-240 (zakres 198-253) |
| HDF, odprowadzanie ciepła | różnica temperatur procesu i powietrza < 8,6 K **i** obroty < 1380 rpm | 115/115 |
| PWF, moc | moc = moment × prędkość kątowa < 3500 W albo > 9000 W | 95/95 |
| OSF, przeciążenie | zużycie × moment > 11 000 (L), 12 000 (M), 13 000 (H) min·Nm | 98/98 |
| RNF, losowa | 0,1% szansy niezależnie od parametrów | nieprzewidywalna z definicji |

**Anomalie etykiet (do opisu w sprawozdaniu):** 9 awarii bez żadnego rodzaju, 18 wierszy z RNF=1 i `Machine failure`=0 (szum etykiet), 24 wiersze z kilkoma rodzajami naraz.

**Pierwsze obserwacje (wstępna EDA):**
- Typ L psuje się najczęściej: L 3,92%, M 2,77%, H 2,09%.
- Średnie dla awarii i braku awarii: moment 50,2 vs 39,6 Nm, zużycie 143,8 vs 106,7 min, obroty 1497 vs 1540 rpm, różnica temperatur 9,4 vs 10,0 K.
- Korelacja z awarią: moment 0,19, zużycie × moment 0,19, moc 0,18, zużycie 0,11, różnica temperatur -0,11.
- Wniosek: trzy z pięciu rodzajów awarii to **progi na cechach pochodnych** (różnica temperatur, moc, zużycie × moment). Model drzewiasty na tych cechach powinien wykryć prawie wszystkie awarie HDF, PWF i OSF; granicę wyznaczają TWF (częściowo losowe) i RNF (całkiem losowe).

**Ograniczenie, które trzeba nazwać:** 10 000 wierszy (0,5 MB) to nie są duże dane. Uzasadnienie użycia Sparka: strumień z Kafki (dane napływają bez końca) i generator, który z tych samych reguł tworzy dowolnie duży zbiór (patrz [PLAN.md](PLAN.md)).

## 6. Wzorce z moich wcześniejszych projektów

Klon repozytorium ML leży w `PROJEKT/ref/ML/` (ignorowany przez gita, aktualizacja: `git -C BIGDATA/PROJEKT/ref/ML pull`).

**Metodyka ML** (notatki: `ref/ML/knowledge/notes/INDEX.md:48-56`):
- wyciek danych: Pipeline uczony tylko na zbiorze uczącym, test na samym końcu (`Lab04...md:28-57`, złote zasady `:254-263`);
- walidacja krzyżowa stratyfikowana, k ≥ 5, wynik `średnia ± odchylenie` (`Lab04...md:221-252`);
- najpierw baseline (klasa większościowa, regresja logistyczna), potem lepsze modele (`Lab05...md:326-332`);
- niezrównoważone klasy: najpierw wagi klas, SMOTE tylko w foldach uczących (`Lab06...md:259-285`);
- metryki: przy 3,39% awarii nie accuracy, tylko recall i F1 klasy awarii oraz PR-AUC (`Lab08...md:299-345`);
- próg decyzyjny dobierany na walidacji, nigdy na teście (`Lab08...md:37-81`);
- interpretacja: ważność cech, SHAP, wyjaśnienie dziedzinowe (`Lab02...md:139-176`);
- dryft w strumieniu: metryki w oknach czasu (`Lab14...md:284-295`).

Notebook wzorcowy: `ref/ML/PROJEKT/notebooks/mateusz_mroz_uci_dermatology.ipynb` (41 komórek: opis zmiennych → EDA z wnioskami → podział → baseline → porównanie → strojenie → test → interpretacja → literatura → wnioski → zapis wyników do CSV). Raport wzorcowy: `ref/ML/PROJEKT/raportv2.md` (Streszczenie, Materiały i metody, Wyniki, Dyskusja z ograniczeniami, Wnioski, Bibliografia).

**Wygląd sprawozdania:** `ROBD_ORACLE/Projekt_v8/Raport_MusicSchoolDB.tex` (pdfLaTeX, `article` 12pt, `babel polish`, marginesy 2,5 cm, strona tytułowa w liniach 24-45, każda sekcja od `\newpage`, scenariusze użycia jako wywołania API w sekcji 8). Wzór nie ma bibliografii ani podświetlania kodu: dopisujemy jedno i drugie.

**Lekcja z projektu RBZ na 4** (`RBZ/PROJEKT/food-wholesaler-distributed-db`): dane wpisane ręcznie (`INSERT`, 5 produktów), brak generatora i brak procedur dodawania rekordów. U nas: symulator strumienia, generator danych i dodawanie odczytów przez API oraz formularz.
