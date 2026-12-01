# Projekt Big Data: notatki i mapa materiałów

Temat: predykcja awarii frezarek na zbiorze AI4I 2020 (Grupa 4: Mateusz Mróz, Jakub Wójcik).
Wymagania prowadzącego: [projekt.txt](projekt.txt). Plan wykonania: [PLAN.md](PLAN.md).

Ścieżki są względne do `BIGDATA/`. `N.md:x` to linia x w `Wykład/Notatki_BigData.md`. Plik pisany do słuchania: bez tabel i rysunków.

## 1. O co chodzi w projekcie (w 5 zdaniach)

1. Frezarka co chwilę wysyła odczyt czujników (temperatury, obroty, moment, zużycie narzędzia).
2. **Kafka** przyjmuje te odczyty jak poczta: producent wrzuca wiadomości do „skrzynki” (topic), a kto chce, ten je czyta.
3. **Spark** czyta strumień z Kafki, liczy cechy i przepuszcza je przez model wytrenowany w **MLlib**. Wynik (ryzyko awarii) odsyła do drugiego topicu.
4. **Back-end** (np. FastAPI) czyta topic z wynikami i podaje je **front-endowi** (strona HTML z wykresami i alertami). Back-end przyjmuje też nowe odczyty z formularza i wysyła je do Kafki.
5. Obok tego **notatnik Jupyter** pokazuje analizę danych (EDA), ETL do Parquet i porównanie modeli, a **sprawozdanie** opisuje całość ze źródłami.

## 2. Pojęcia (do sprawozdania i obrony)

Każde pojęcie: najpierw wyjaśnienie, w nawiasie gdzie to jest w materiałach.

- **Hadoop**: platforma do przechowywania i przetwarzania dużych danych na wielu zwykłych komputerach naraz. (`N.md:254-278`, Wykład 1, strony 39-42)
- **HDFS**: system plików Hadoopa. Dzieli plik na bloki po 128 MB i trzyma każdy blok w trzech kopiach na różnych maszynach. Spis, gdzie co leży, prowadzi NameNode. (`N.md:362-416`, Wykład 1, strony 72-86; komendy w `Lab1/Lab01.txt:57-101`)
- **YARN**: zarządca klastra, który rozdziela procesor i pamięć między programy. (`N.md:286-298`)
- **MapReduce**: starszy sposób liczenia w dwóch fazach, map i reduce. Wyniki pośrednie zapisuje na dysk, dlatego jest wolniejszy od Sparka. (`N.md:291`, `Wykład/Sciaga.md:13`)
- **Spark**: silnik, który liczy na wielu maszynach w pamięci. Ma części: Core, SQL, Streaming, MLlib i GraphX. (`N.md:36`)
- **RDD**: podstawowa struktura Sparka, czyli rozproszony zbiór obiektów, którego nie da się zmienić. Zgubioną część Spark odtwarza z historii przekształceń. (`Lab2/Spark_TRANSFORMATIONS AND ACTIONS.pdf` strona 4, `N.md:1381-1394`)
- **DataFrame**: rozproszona tabela z nazwanymi kolumnami. Na niej pracuje MLlib i na niej piszemy cały projekt. (`N.md:1387-1400`)
- **Transformacja i akcja**: transformacja, na przykład filter albo select, tylko dopisuje krok do planu. Akcja, na przykład count albo write, dopiero uruchamia liczenie. (`Spark_TRANSFORMATIONS AND ACTIONS.pdf` od strony 6, `N.md:1605`)
- **Leniwe wykonanie i DAG**: Spark zbiera wszystkie kroki w graf i liczy go dopiero przy akcji, więc może całość zoptymalizować. (`Lab2/Colab_and_PySpark.ipynb` komórka 9; DAG przy Tez w `N.md:1216-1228`)
- **Kafka**: system, który przyjmuje wiadomości od nadawców i trzyma je dla odbiorców, jak poczta. (`N.md:3094-3106`, Wykład 4, strony 6-7)
- **Broker**: jeden serwer Kafki. Kilka brokerów to klaster. (`N.md:3069`, `N.md:3122-3132`)
- **Topic**: nazwana skrzynka na wiadomości jednego rodzaju, u nas „odczyty” i „predykcje”. (`N.md:3064-3074`)
- **Partycja**: kawałek topicu. Wiadomości dopisują się w nim na końcu, a kilka partycji pozwala czytać równolegle. (`N.md:3053-3062`, `N.md:3108-3120`)
- **Producent i konsument**: producent wysyła do topicu, konsument z niego czyta. Nie muszą o sobie nic wiedzieć. (`N.md:3021-3036`, kod w `N.md:3437-3485`)
- **Offset**: numer miejsca w partycji, do którego konsument już doczytał. Po awarii czyta od tego miejsca dalej. (`N.md:3087-3092`)
- **ZooKeeper i KRaft**: wykład opisuje ZooKeepera, ale Kafka 4 już go nie potrzebuje i działa w trybie KRaft. (`N.md:3076-3085`, `Lab5/Lab3_Kafka4.x.pdf` strony 3-5)
- **Structured Streaming**: Spark traktuje strumień jak tabelę, do której ciągle dochodzą wiersze, i liczy ją małymi paczkami. (`N.md:3156-3170`, `N.md:3296-3424`)
- **Okno i watermark**: okno to podsumowanie z kawałka czasu, na przykład z ostatniej minuty. Watermark mówi, jak długo czekać na spóźnione wiadomości. (`Lab5/3_sliding_window.py`, `Lab5/5_watermark.py:1-22`)
- **Pipeline w MLlib**: łańcuch kroków od surowych kolumn do predykcji, na przykład zamiana tekstu na liczby, sklejenie cech w wektor i klasyfikator. (`N.md:1736-1771`, `Lab6/ml_3.py:13-36`)
- **CrossValidator**: dobiera ustawienia modelu, sprawdzając je kilka razy na różnych kawałkach danych. (`Wykład/Wykład_2.pdf` strona 71, `N.md:2258-2333`)

Do powtórki przed obroną: `quiz/index.html` (251 pytań, moduł „Kafka i Spark Streaming” ma 78), `Wykład/Test_BigData_1.md` (40 pytań z kluczem).
Uwaga: cudzy tutorial w `Lab2/Colab_and_PySpark.ipynb` [9] myli się w dwóch miejscach: GraphX to obliczenia na grafach, nie wizualizacja, a PySpark nie zamienia kodu na MapReduce.

## 3. Co już jest z labów i co z tego bierzemy

Wszystkie laby są zrobione. Po kolei, co z nich bierzemy:

- **Lab 1**, HDFS na sandboxie: tylko teoria HDFS do sprawozdania.
- **Lab 2**, Spark w Colabie, DataFrame i SQL: przykłady zapytań w Spark SQL.
- **Lab 3**, Spark z MongoDB i PostgreSQL w Dockerze: dowód, że Dockera już używaliście, i sposób dociągania pakietów do Sparka (notatnik `lab3_wykonany.ipynb`, komórka 4).
- **Lab 4**, Spark lokalnie, ETL do Parquet i ORC: cały wzór przygotowania danych. Czyszczenie w komórce 29, zapis Parquet w komórce 42, ORC w 43, porównanie rozmiarów w 44, wykres w 18 (notatnik `lab4_spark_lokalny.ipynb`).
- **Lab 5**, Kafka i Spark Streaming: czytanie z Kafki (`_common.py`, linie 5-30), okna czasowe (`3_sliding_window.py`, `4_tumbling_window.py`, `5_watermark.py`) i wysyłanie wyniku do drugiego topicu (`6_srednia_do_topicSR.py`, linie 15-29).
- **Lab 6**, MLlib i Kafka na literach: najważniejszy, bo to szkielet całego projektu. Trening i zapis modelu (`ml_3.py`), miary jakości (`ml_4.py`), producent Kafki (`ml_5.py`, linie 12-28), model na strumieniu (`ml_6.py`, linie 14-46).
- **Lab 7**, rekomendacje ALS: nic, to inny rodzaj zadania.

Back-endu i front-endu nie było na żadnym labie, więc tę część piszemy od zera.

## 4. Środowisko i pułapki

- Projekt działa w Dockerze; lokalną instalację z labów (`C:\BigData`: Java 21, PySpark 4.3.0, winutils) przeniosłem 1.12.2026 do Kosza. Lab 4 i Lab 6 uruchomione lokalnie by jej potrzebowały.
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

**Struktura:** plik CSV, 10 000 wierszy, 14 kolumn, bez braków i bez duplikatów.

Kolumny po kolei:

- **UDI**: numer wiersza od 1 do 10 000. Nie jest cechą.
- **Product ID**: identyfikator produktu, każdy inny. Nie jest cechą; jego pierwsza litera to typ.
- **Type**: jakość produktu. L, czyli niska, to 6000 wierszy, M, czyli średnia, 2997, a H, czyli wysoka, 1003.
- **Air temperature**: temperatura powietrza w kelwinach, od 295,3 do 304,5, średnio 300.
- **Process temperature**: temperatura procesu w kelwinach, od 305,7 do 313,8, średnio 310.
- **Rotational speed**: obroty na minutę, od 1168 do 2886, średnio 1539.
- **Torque**: moment obrotowy w niutonometrach, od 3,8 do 76,6, średnio 40.
- **Tool wear**: ile minut pracuje narzędzie, od 0 do 253, średnio 108.
- **Machine failure**: to przewidujemy. 1 to awaria, 0 to brak. Awarii jest 339, czyli 3,39 procent.
- **TWF, HDF, PWF, OSF, RNF**: pięć kolumn z rodzajem awarii. Nie mogą być cechami, bo zdradzają odpowiedź: jeśli któraś ma jedynkę, to wiadomo, że była awaria.

**Rodzaje awarii i reguły, według których autor je wygenerował.** Reguły pochodzą z opisu zbioru na UCI. Trzy z nich sprawdziłem na danych i zgadzają się co do wiersza.

- **TWF, zużycie narzędzia**: narzędzie psuje się albo jest wymieniane w losowym momencie, gdy przepracowało od 200 do 240 minut. Takich awarii jest 46, z czego 43 mieszczą się w tym przedziale.
- **HDF, przegrzanie**: awaria, gdy różnica temperatury procesu i powietrza jest mniejsza niż 8,6 kelwina i jednocześnie obroty są poniżej 1380. Takich awarii jest 115 i wszystkie spełniają regułę.
- **PWF, moc**: awaria, gdy moc, czyli moment razy prędkość kątowa, jest poniżej 3500 albo powyżej 9000 watów. 95 awarii, wszystkie spełniają regułę.
- **OSF, przeciążenie**: awaria, gdy zużycie narzędzia razy moment przekracza 11 000 dla typu L, 12 000 dla M i 13 000 dla H. 98 awarii, wszystkie spełniają regułę.
- **RNF, awaria losowa**: zdarza się z szansą jedna dziesiąta procenta, niezależnie od czegokolwiek. Tego nie da się przewidzieć.

**Ułożenie w czasie.** Plik nie ma kolumny z czasem, ale wiersze idą po kolei: zużycie narzędzia rośnie z wiersza na wiersz (0, 3, 5, 7, 9 i dalej), a średnia temperatura powietrza w kolejnych tysiącach wierszy wędruje od 297,5 do 302,7 kelwina. Awarie się skupiają: w wierszach od 4000 do 4999 jest 134 awarii, w tym 108 ze 115 przegrzań, a w pozostałych tysiącach od 17 do 29.

**Same reguły jako model.** Trzy reguły (przegrzanie, moc, przeciążenie) zapisane jako zwykłe warunki wyłapują 287 z 339 awarii, czyli 84,7 procent, i nie dają ani jednego fałszywego alarmu. Pozostałe 52 awarie to głównie awarie zużycia narzędzia, losowe i 9 bez rodzaju.

**Anomalie etykiet (do opisu w sprawozdaniu):** 9 awarii bez żadnego rodzaju, 18 wierszy z RNF=1 i `Machine failure`=0 (szum etykiet), 24 wiersze z kilkoma rodzajami naraz.

**Pierwsze obserwacje (wstępna EDA):**
- Typ L psuje się najczęściej: L 3,92%, M 2,77%, H 2,09%.
- Średnie dla awarii i braku awarii: moment 50,2 vs 39,6 Nm, zużycie 143,8 vs 106,7 min, obroty 1497 vs 1540 rpm, różnica temperatur 9,4 vs 10,0 K.
- Korelacja z awarią: moment 0,19, zużycie × moment 0,19, moc 0,18, zużycie 0,11, różnica temperatur -0,11.
- Wniosek: trzy z pięciu rodzajów awarii to **progi na cechach pochodnych** (różnica temperatur, moc, zużycie × moment). Model drzewiasty na tych cechach powinien wykryć prawie wszystkie awarie HDF, PWF i OSF; granicę wyznaczają TWF (częściowo losowe) i RNF (całkiem losowe).

**Ograniczenie, które trzeba nazwać:** 10 000 wierszy (0,5 MB) to nie są duże dane. Uzasadnienie użycia Sparka: strumień z Kafki, w którym dane napływają bez końca, i mały generator, który z tych samych reguł tworzy nowe odczyty (patrz [PLAN.md](PLAN.md)).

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

Notebook wzorcowy: `ref/ML/PROJEKT/notebooks/mateusz_mroz_uci_dermatology.ipynb`. Ma 41 komórek w kolejności: opis zmiennych, analiza z wnioskami, podział danych, model bazowy, porównanie modeli, strojenie, test, interpretacja, literatura, wnioski i zapis wyników do CSV. Raport wzorcowy: `ref/ML/PROJEKT/raportv2.md` (Streszczenie, Materiały i metody, Wyniki, Dyskusja z ograniczeniami, Wnioski, Bibliografia).

**Wygląd sprawozdania:** robimy w Wordzie. Układ bierzemy z `ROBD_ORACLE/Projekt_v8/Raport_MusicSchoolDB.pdf`: strona tytułowa z uczelnią, tytułem, przedmiotem i autorami, spis treści, każdy rozdział od nowej strony, scenariusze użycia opisane krok po kroku. Dopisujemy bibliografię, której tamten raport nie miał.

**Lekcja z projektu RBZ na 4** (`RBZ/PROJEKT/food-wholesaler-distributed-db`): dane wpisane ręcznie (`INSERT`, 5 produktów), brak generatora i brak procedur dodawania rekordów. U nas: symulator strumienia, generator danych i dodawanie odczytów przez API oraz formularz.
