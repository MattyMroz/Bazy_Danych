# Egzamin kompetencyjny - część pisemna (egzamin próbny)

> Wersja 2: odpowiedzi wzorcowe na wszystkie pytania arkusza, z pytaniami oceniającymi włącznie. Fakty o Spotify pochodzą z opisu przypadku (0.0.spotify_case.pdf), pojęcia i mechanizmy z wykładów z baz danych (MS SQL Server, PIABD, RBZ, Big Data, NoSQL). Na egzaminie wybiera się jedno pytanie oceniające; tu są opracowane wszystkie trzy.

| Pole | Wartość |
|---|---|
| Imię i nazwisko studenta | Mateusz Mróz |
| Nr indeksu | 251190 |
| Kierunek studiów / specjalność | Informatyka / Eksploracja, analiza i bazy danych |
| Poziom studiów | studia I stopnia |
| Tytuł przypadku | Egz. PRÓBNY SPOTIFY Przykład |

## Pytania podstawowe

### Pytanie 11: Przedstaw wady i zalety relacyjnych baz danych na przykładzie serwisu Spotify.

Z opisu przypadku wynika, że Spotify używa relacyjnej bazy PostgreSQL obok nierelacyjnej Cassandry, a pliki audio trzyma poza bazą (Amazon S3, pamięć podręczna klienta, CDN). Ten podział dobrze pokazuje, gdzie model relacyjny wygrywa, a gdzie przegrywa.

**Zalety (gdzie Spotify z nich korzysta):**
- **Transakcje ACID.** Płatność za abonament Premium, zmiana planu, zmiana danych konta muszą się wykonać w całości albo wcale. Dla 138 mln płacących użytkowników błąd w rozliczeniu to realne pieniądze.
- **Integralność danych wymuszana przez bazę.** Klucze główne i obce, UNIQUE, CHECK, NOT NULL. Przykład: utwór na playliście musi istnieć w katalogu, a użytkownik nie może mieć dwóch aktywnych subskrypcji naraz.
- **Reguły biznesowe w bazie.** Limit 5 urządzeń do słuchania offline (opisany w przypadku) da się wymusić wyzwalaczem albo procedurą, niezależnie od tego, który z ponad stu mikroserwisów zapisuje dane.
- **Język SQL i złożone zapytania.** Złączenia, agregacje, funkcje okna; raporty dla wytwórni i artystów, rozliczenia, zestawienia.
- **Normalizacja.** Dane artysty, albumu czy licencji zapisane raz, bez rozjeżdżających się kopii.
- **Dojrzałe narzędzia:** kopie zapasowe z odtwarzaniem do punktu w czasie, replikacja, uprawnienia na poziomie obiektów, optymalizator zapytań i indeksy.

**Wady (dlaczego Spotify potrzebuje też innych systemów):**
- **Trudne skalowanie poziome.** Relacyjną bazę skaluje się głównie w pionie (mocniejszy serwer); rozproszenie jej na wiele węzłów wymaga partycjonowania, replikacji i transakcji rozproszonych. Przy 8 mln zdarzeń na sekundę i ponad 350 TB surowych zdarzeń dziennie jeden relacyjny serwer nie wystarczy.
- **Sztywny schemat.** Ponad 500 typów zdarzeń, które często się zmieniają; każda zmiana struktury tabeli to migracja (ALTER TABLE) na dużych tabelach.
- **Koszt złączeń i blokad przy bardzo dużym ruchu zapisu**, np. przy zapisywaniu każdego odtworzenia utworu.
- **Słabe dopasowanie do danych niestrukturalnych.** Pliki audio nie powinny leżeć w tabeli; dlatego są w S3 i CDN, a baza trzyma tylko ich metadane i adresy.
- **Dostępność przy rozproszeniu (twierdzenie CAP).** Przy awarii sieci między centrami danych system z silną spójnością musi odrzucać część żądań; dla historii odsłuchań lepsza jest dostępność, którą daje Cassandra.

**Wniosek:** relacyjna baza jest właściwa dla danych transakcyjnych (konta, płatności, licencje, katalog), a nie dla strumienia zdarzeń i plików. Spotify łączy oba światy (polyglot persistence).

### Pytanie 12: Wyjaśnij znaczenie terminu: relacyjny model bazy danych - podaj przykład takiego modelu.

Relacyjny model danych zaproponował E. F. Codd (1970). Dane przechowuje się w **relacjach**, czyli tabelach:
- **relacja (tabela)** to zbiór krotek o tym samym schemacie;
- **krotka (wiersz, rekord)** to jeden obiekt, np. jeden utwór;
- **atrybut (kolumna)** ma nazwę i **dziedzinę** (typ i dopuszczalne wartości);
- **klucz główny (PK)** jednoznacznie identyfikuje wiersz;
- **klucz obcy (FK)** wskazuje na klucz główny innej tabeli i tak powstają związki 1:1, 1:N, a M:N przez tabelę pośrednią;
- **ograniczenia integralności**: encji (PK niepusty i unikalny), referencyjna (FK wskazuje istniejący wiersz), dziedzinowa (CHECK, NOT NULL);
- operacje opisuje **algebra relacyjna** (selekcja, projekcja, złączenie, suma, różnica), a w praktyce język **SQL**;
- schemat projektuje się przez **normalizację** (1NF, 2NF, 3NF, BCNF), żeby usunąć redundancję i anomalie modyfikacji.

**Przykład (fragment modelu dla Spotify):**

| Tabela | Kolumny | Związki |
|---|---|---|
| Uzytkownik | IdUzytkownika (PK), Email (UNIQUE), Kraj, DataRejestracji | 1:N z Subskrypcja, 1:N z Playlista, 1:N z Urzadzenie |
| Subskrypcja | IdSubskrypcji (PK), IdUzytkownika (FK), Plan, DataOd, DataDo | N:1 z Uzytkownik |
| Artysta | IdArtysty (PK), Nazwa | 1:N z Album |
| Album | IdAlbumu (PK), IdArtysty (FK), Tytul, RokWydania | 1:N z Utwor |
| Utwor | IdUtworu (PK), IdAlbumu (FK), Tytul, CzasTrwania, AdresPlikuS3 | M:N z Playlista |
| Playlista | IdPlaylisty (PK), IdUzytkownika (FK), Nazwa | M:N z Utwor |
| PlaylistaUtwor | IdPlaylisty (FK), IdUtworu (FK), Pozycja; PK(IdPlaylisty, Pozycja) | tabela pośrednia M:N |

Zapytanie „utwory z playlisty X z nazwą artysty” to złączenie czterech tabel: PlaylistaUtwor, Utwor, Album, Artysta.

### Pytanie 13: Przedstaw potrzebę wykorzystania bazy relacyjnej i platformy Hadoop na przykładzie aplikacji Spotify. Do czego stosuje się tego typu systemy?

Spotify ma dwa różne rodzaje pracy na danych i każdy wymaga innego systemu.

**Baza relacyjna (przetwarzanie transakcyjne, OLTP):**
- wiele krótkich operacji odczytu i zapisu na małej liczbie wierszy, z odpowiedzią w milisekundach;
- dane wymagające spójności i transakcji: konta, logowanie, płatności i subskrypcje, katalog utworów i licencje w krajach, playlisty;
- w przypadku: PostgreSQL.

**Hadoop (przetwarzanie wsadowe dużych zbiorów, OLAP / Big Data):**
- **HDFS** przechowuje pliki w blokach rozproszonych na wielu tanich serwerach, każdy blok w kilku kopiach (domyślnie 3), więc awaria dysku nie gubi danych;
- **YARN** przydziela zasoby klastra, a **MapReduce** (albo Spark, Hive) przetwarza dane tam, gdzie leżą, równolegle na wielu węzłach;
- na wykładzie z RBZ padło pytanie, czy Hadoop to hurtownia danych; odpowiedź brzmi: nie, to rozproszony system przechowywania i przetwarzania plików, na którym można zbudować hurtownię (np. Hive).

**Do czego Hadoop w Spotify:**
- składowanie surowych zdarzeń: ponad 350 TB dziennie, ponad 500 typów zdarzeń, zbieranych przez Kafkę (opis przypadku: do 8 mln zdarzeń na sekundę);
- trenowanie modeli rekomendacji (Collaborative Filtering na macierzy użytkownik-utwór, NLP, analiza audio), które przelicza się okresowo na całej historii odsłuchań;
- rozliczenia z wytwórniami (liczba odtworzeń utworu w kraju i miesiącu), raporty dla artystów, analiza testów A/B i błędów.

**Przepływ:** aplikacja i mikroserwisy, potem Kafka, potem HDFS (surowe zdarzenia), potem zadania wsadowe (MapReduce, Spark), a wyniki (np. lista Discover Weekly dla użytkownika) trafiają do szybkiej bazy, z której czyta aplikacja.

**Ogólnie:** bazy relacyjne stosuje się do obsługi bieżących operacji biznesowych z gwarancją spójności, a Hadoop do taniego składowania i równoległej analizy danych zbyt dużych lub zbyt różnorodnych dla jednego serwera (logi, kliknięcia, dane z czujników, uczenie modeli).

## Pytania sprawdzające

### Pytanie 21: Dlaczego i do czego w bazach danych wykorzystuje się procedury wyzwalane?

Procedura wyzwalana (wyzwalacz, trigger) to procedura składowana, której nie wywołuje się ręcznie: serwer uruchamia ją automatycznie, gdy zajdzie określone zdarzenie. Wykonuje się w tej samej transakcji co instrukcja, która ją wywołała, więc ROLLBACK w wyzwalaczu cofa całą operację.

**Rodzaje (MS SQL Server):**
- **DML**: na INSERT, UPDATE, DELETE w tabeli lub widoku; **AFTER** (po wykonaniu instrukcji) albo **INSTEAD OF** (zamiast instrukcji, np. żeby umożliwić modyfikację widoku złożonego z kilku tabel);
- **DDL**: na CREATE, ALTER, DROP w bazie lub na serwerze, np. blokada usuwania tabel;
- **LOGON**: przy logowaniu użytkownika.
W T-SQL wyzwalacz widzi pseudotabele **inserted** i **deleted**; w Oracle odpowiednio :NEW i :OLD (wyzwalacze wierszowe FOR EACH ROW).

**Do czego się je stosuje:**
- złożone reguły integralności, których nie wyrazi CHECK ani klucz obcy, np. limit 5 urządzeń offline na konto w Spotify;
- audyt i historia zmian: kto, kiedy i co zmienił (np. zmiana planu abonamentu);
- utrzymanie danych pochodnych: liczniki, sumy, pola zdenormalizowane (np. liczba utworów na playliście);
- modyfikowalne widoki (INSTEAD OF), także widoki rozproszone;
- blokowanie niebezpiecznych operacji DDL i rejestrowanie zmian schematu.

**Dlaczego w bazie, a nie w aplikacji:** reguła działa zawsze, niezależnie od tego, która aplikacja lub który z ponad stu mikroserwisów zapisuje dane, i nie da się jej obejść zapisem z pominięciem aplikacji.

```
CREATE TRIGGER trg_LimitUrzadzenOffline ON UrzadzenieOffline
AFTER INSERT AS
BEGIN
  IF EXISTS (SELECT u.IdUzytkownika
             FROM UrzadzenieOffline u
             JOIN inserted i ON i.IdUzytkownika = u.IdUzytkownika
             GROUP BY u.IdUzytkownika
             HAVING COUNT(*) > 5)
  BEGIN
    RAISERROR('Przekroczono limit 5 urzadzen offline', 16, 1);
    ROLLBACK TRANSACTION;
  END
END
```

**Wady:** logika ukryta przed programistą aplikacji, dodatkowy koszt każdego zapisu, wyzwalacze kaskadowe trudne do śledzenia. Dlatego stosuje się je tam, gdzie reguła musi być nienaruszalna, a nie do całej logiki biznesowej.

### Pytanie 22: Czym się różni indeks grupowany od indeksu niegrupowanego?

Oba indeksy w MS SQL Server mają strukturę B-drzewa; różnią się tym, co leży na poziomie liści.

| Cecha | Indeks grupowany (CLUSTERED) | Indeks niegrupowany (NONCLUSTERED) |
|---|---|---|
| Poziom liści | same wiersze danych: tabela jest fizycznie posortowana według klucza indeksu | klucz indeksu i wskaźnik do wiersza (RID w stercie albo klucz indeksu grupowanego) |
| Liczba na tabelę | jeden, bo dane można posortować tylko w jednym porządku | wiele (w SQL Server do 999) |
| Tworzony automatycznie | domyślnie dla PRIMARY KEY | domyślnie dla UNIQUE |
| Unikalność | nie musi być unikalny | nie musi być unikalny |
| Odczyt | po znalezieniu klucza dane są od razu; bardzo dobry dla zakresów (BETWEEN, ORDER BY) | po znalezieniu klucza często potrzebny dodatkowy odczyt wiersza (key lookup), chyba że indeks pokrywa zapytanie (INCLUDE) |
| Koszt zapisu | wstawianie w środek zakresu dzieli strony i fragmentuje tabelę | każdy indeks to dodatkowa struktura do aktualizacji przy INSERT, UPDATE, DELETE |

Na laboratorium próba utworzenia drugiego indeksu grupowanego kończy się błędem 1902: „Cannot create more than one clustered index on table”. Indeksów na kluczach obcych SQL Server nie tworzy sam.

**Przykład dla Spotify:** historia odsłuchań z indeksem grupowanym na (IdUzytkownika, DataOdtworzenia), bo typowe zapytanie czyta zakres dat jednego użytkownika; na tabeli Utwor indeks niegrupowany na Tytul do wyszukiwania i drugi na IdAlbumu do złączeń.

### Pytanie 23: Co to są metadane? Do czego można je wykorzystać.

Metadane to **dane o danych**: opisują strukturę, znaczenie, pochodzenie i sposób użycia innych danych. Nie są to dane o zachowaniu użytkownika; historia odsłuchań to zwykłe dane (zdarzenia), a metadanymi są np. opis jej schematu i jej pochodzenie.

**Rodzaje:**
- **opisowe (biznesowe):** tytuł, artysta, album, gatunek, rok, czas trwania, kod ISRC utworu, tempo, okładka;
- **strukturalne i techniczne:** schemat bazy (tabele, kolumny, typy, klucze, indeksy), statystyki rozkładu danych, format i rozmiar pliku audio, kodek; w SQL Server dostępne w katalogu systemowym (INFORMATION_SCHEMA, sys.tables, sys.indexes);
- **administracyjne:** właściciel, uprawnienia, licencje i kraje, w których utwór wolno odtwarzać, data dodania, okres przechowywania;
- **o pochodzeniu (lineage):** z jakiego źródła i jakim procesem powstał zbiór danych.

**Wykorzystanie:**
- wyszukiwanie i prezentacja treści: w przypadku Spotify statyczne indeksy służą właśnie do wyszukiwania i prezentacji metadanych;
- rekomendacje oparte na treści (gatunek, tempo, opisy przetwarzane przez NLP), zwłaszcza dla nowych utworów bez historii odsłuchań;
- optymalizator zapytań korzysta ze statystyk i definicji indeksów przy wyborze planu wykonania;
- zarządzanie prawami autorskimi: blokowanie utworu w krajach bez licencji, rozliczenia z wytwórniami;
- katalog danych i zgodność z RODO: które kolumny zawierają dane osobowe, kto ma do nich dostęp, ile czasu je przechowywać;
- generowanie kodu i dokumentacji z opisu schematu.

## Pytania analityczne

### Pytanie 31: Zaproponuj strategię wykonywania kopii bezpieczeństwa w bazach relacyjnych i nierelacyjnych.

**1. Cele przed techniką.** Dla każdej grupy danych ustalam:
- **RPO** (Recovery Point Objective): ile danych wolno stracić;
- **RTO** (Recovery Time Objective): jak szybko system ma znów działać.

Dla płatności i kont w Spotify RPO wynosi kilka minut albo zero, dla surowych zdarzeń wystarczy możliwość ponownego wczytania z Kafki, a pliki audio można odtworzyć z kopii w S3.

**2. Baza relacyjna (MS SQL Server; analogicznie PostgreSQL):**
- model odzyskiwania **FULL**, żeby był dostępny backup dziennika transakcji;
- harmonogram: **pełna** kopia raz w tygodniu, **różnicowa** codziennie, **dziennik transakcji** co 5-15 minut (to wyznacza RPO);
- odtwarzanie: najpierw **tail-log backup** (koniec dziennika z uszkodzonej bazy), potem pełna, ostatnia różnicowa i kolejne dzienniki z opcją **NORECOVERY**, ostatni z **RECOVERY**; można odtworzyć stan do punktu w czasie (STOPAT), np. sprzed przypadkowego DELETE;
- w PostgreSQL odpowiednik to pg_basebackup i archiwizacja plików WAL (Point-in-Time Recovery);
- automatyzacja przez **SQL Server Agent** albo **Maintenance Plan**, z powiadomieniem e-mail (Database Mail) o niepowodzeniu.

**3. Bazy nierelacyjne i Big Data:**
- **Cassandra:** replikacja z replication factor 3 w kilku centrach danych chroni przed awarią węzła, ale nie przed błędem użytkownika; dlatego dodatkowo nodetool snapshot okresowo i backup przyrostowy SSTable do magazynu obiektów;
- **MongoDB:** replica set chroni dostępność; kopie przez mongodump albo snapshoty systemu plików, a oplog pozwala odtworzyć stan do punktu w czasie;
- **HDFS:** replikacja bloków (domyślnie 3) to nie backup; potrzebne snapshoty HDFS i kopia do innego klastra (distcp).

**4. Zasady wspólne:**
- **reguła 3-2-1:** 3 kopie danych, na 2 różnych nośnikach, 1 poza główną lokalizacją (inny region chmury);
- **replikacja i RAID nie zastępują kopii zapasowej:** błędny DELETE albo szyfrowanie przez ransomware natychmiast trafia też na replikę;
- weryfikacja: suma kontrolna (WITH CHECKSUM), RESTORE VERIFYONLY i przede wszystkim regularne **próbne odtworzenie** na osobnym serwerze z pomiarem RTO;
- szyfrowanie kopii i kontrola dostępu, bo kopia zawiera te same dane osobowe co baza;
- polityka retencji (np. dzienne przez 14 dni, tygodniowe przez 3 miesiące) i usuwanie danych zgodnie z RODO.

### Pytanie 32: Przedstaw i omów możliwości przechowywania danych w rozproszonym systemie baz danych (model relacyjny). Jakie alternatywne rozwiązania w stosunku do takiego rozwiązania można zastosować?

Rozproszona baza danych to logicznie jedna baza, której dane leżą fizycznie w kilku węzłach połączonych siecią. Według zasady podstawowej C. J. Date'a dla użytkownika system rozproszony ma wyglądać dokładnie jak lokalny (przezroczystość położenia, fragmentacji i replikacji).

**Możliwości przechowywania danych:**
- **Fragmentacja pozioma:** wiersze dzielone według warunku, np. użytkownicy z Europy w węźle EU, z Ameryki w węźle US; zapytania lokalne są szybkie, a dane bliżej użytkownika.
- **Fragmentacja pionowa:** kolumny dzielone między węzły (z powtórzonym kluczem), np. dane logowania osobno od danych profilu.
- **Fragmentacja mieszana:** połączenie obu.
- **Replikacja:** te same dane w wielu węzłach, pełna lub częściowa. W SQL Server: **migawkowa** (okresowa kopia całości, gdy dane zmieniają się rzadko), **transakcyjna** (zatwierdzone transakcje z dziennika przesyłane w krótkim czasie do subskrybentów), **scalająca** (zmiany w wielu miejscach, z rozstrzyganiem konfliktów, np. dla klientów offline).
- **Alokacja:** decyzja, który fragment i ile replik trafia do którego węzła, na podstawie tego, skąd i jak często są czytane i zapisywane.
- **Partycjonowanie w klastrze** (np. DB2 DPF): wiersze rozdzielane funkcją skrótu klucza dystrybucji, zapytanie dzielone na podzapytania wykonywane równolegle, koordynator scala wyniki.

**Mechanizmy dostępu:** serwery połączone (Linked Server) i zapytania rozproszone w SQL Server, łącza bazodanowe (database link) w Oracle, transakcje rozproszone z protokołem dwufazowego zatwierdzania (2PC, koordynator MS DTC), widoki rozproszone z wyzwalaczami INSTEAD OF.

**Ograniczenia:** opóźnienia sieci, blokowanie zasobów w 2PC (gdy koordynator zawiedzie, uczestnicy czekają), konflikty w replikacji scalającej, złożona administracja i kopie zapasowe każdej partycji osobno; zgodnie z twierdzeniem CAP przy podziale sieci trzeba wybrać spójność albo dostępność.

**Alternatywy:**
- **bazy NoSQL zaprojektowane do rozproszenia:** Cassandra (bez węzła głównego, haszowanie spójne, konfigurowalny poziom spójności; używana przez Spotify), MongoDB (sharding i replica set), magazyny klucz-wartość (Redis jako pamięć podręczna);
- **bazy NewSQL:** model relacyjny i SQL z automatycznym rozproszeniem i transakcjami ACID między węzłami (Google Cloud Spanner, CockroachDB);
- **zarządzane bazy w chmurze z replikami odczytu** (np. Cloud SQL na Google Cloud, na którą Spotify przeniosło się w 2015 roku według przypadku);
- **rozproszone systemy plików i jeziora danych** (HDFS, magazyn obiektów) z przetwarzaniem przez Hive i Spark do analityki;
- **magazyn obiektów i CDN** dla plików (w Spotify audio w S3 i CDN zamiast w bazie);
- **architektura mikroserwisów z bazą na serwis** i komunikacją zdarzeniami (Kafka) zamiast jednej rozproszonej bazy.

### Pytanie 33: Porównaj technikę dostępu do danych w oparciu odwzorowanie obiektowej architektury systemu informatycznego na relacyjną bazę danych (ORM) oraz alternatywne rozwiązania?

**ORM (Object-Relational Mapping)** to warstwa, która odwzorowuje klasy aplikacji na tabele, obiekty na wiersze, a referencje między obiektami na klucze obce. Programista operuje obiektami, a ORM generuje SQL. Przykłady: Hibernate/JPA (Java), Entity Framework (C#), SQLAlchemy i Django ORM (Python).

**Problem, który ORM rozwiązuje (niedopasowanie impedancji):** obiekty mają dziedziczenie, kolekcje, tożsamość i nawigację po referencjach, a relacje mają tabele, klucze i złączenia.

**Zalety ORM:**
- szybsza praca przy typowym CRUD, mniej powtarzalnego kodu;
- niezależność od dialektu SQL i silnika;
- zapytania parametryzowane, więc ochrona przed SQL injection;
- śledzenie zmian, jednostka pracy (unit of work), transakcje i migracje schematu.

**Wady ORM:**
- problem **N+1 zapytań** przy leniwym ładowaniu (lista 100 playlist i osobne zapytanie o utwory każdej);
- mniejsza kontrola nad generowanym SQL i planem wykonania;
- narzut wydajności, słabe operacje masowe;
- abstrakcja „przecieka”: przy złożonych raportach i tak trzeba znać SQL.

**Alternatywy:**

| Technika | Opis | Kiedy |
|---|---|---|
| Czysty SQL przez sterownik (JDBC, ADO.NET, psycopg) | pełna kontrola nad zapytaniem, ręczne mapowanie wyników | zapytania krytyczne dla wydajności, raporty |
| Micro-ORM (Dapper, MyBatis) | mapuje wyniki SQL na obiekty, ale SQL pisze programista | kompromis wydajności i wygody |
| Query builder (jOOQ, Knex) | budowanie SQL w kodzie z kontrolą typów | dynamiczne zapytania |
| Procedury składowane i widoki | logika dostępu w bazie, aplikacja woła procedurę | wspólne reguły dla wielu aplikacji, bezpieczeństwo (uprawnienia tylko do procedur) |
| Obiektowo-relacyjne typy bazy (Oracle: CREATE TYPE, tabele obiektowe, REF) | obiekty przechowywane w bazie natywnie | model z dziedziczeniem i metodami w bazie |
| ODM i bazy dokumentowe (MongoDB z Mongoose, Spring Data MongoDB) | obiekt zapisywany jako dokument JSON/BSON, bez mapowania na tabele | dane zagnieżdżone, zmienny schemat |
| Sterowniki baz NoSQL (CQL dla Cassandry) | model danych projektowany pod konkretne zapytania, bez złączeń | bardzo duży ruch, skalowanie poziome |

**Na przykładzie Spotify:** w małym mikroserwisie z prostym CRUD (np. ustawienia konta) ORM przyspiesza pracę; w serwisach o dużym ruchu (historia odsłuchań w Cassandrze, wyszukiwanie) dostęp idzie bezpośrednio przez sterownik i zapytania zaprojektowane ręcznie. ORM nie jest więc przeciwieństwem bazy dokumentowej; to sposób dostępu do bazy relacyjnej, a decyzja o technice zależy od ruchu, złożoności zapytań i wymagań spójności.

## Pytania oceniające

### Pytanie 41: Porównaj na przykładzie analizę danych w oparciu o relacyjny model danych oraz przetwarzanie w oparciu o platformę programistyczną dla obliczeń rozproszonych Apache Spark?

**Przykład:** „10 najczęściej odtwarzanych utworów w Polsce w ostatnim tygodniu”.

W bazie relacyjnej (SQL Server):
```
SELECT TOP 10 u.Tytul, COUNT(*) AS LiczbaOdtworzen
FROM Odtworzenie o
JOIN Utwor u ON u.IdUtworu = o.IdUtworu
WHERE o.Kraj = 'PL' AND o.Data >= DATEADD(day, -7, GETDATE())
GROUP BY u.Tytul
ORDER BY LiczbaOdtworzen DESC;
```

W Apache Spark (PySpark, dane w plikach Parquet na HDFS):
```
(spark.read.parquet("hdfs:///events/play")
   .filter((col("country") == "PL") & (col("date") >= date_sub(current_date(), 7)))
   .join(tracks, "track_id")
   .groupBy("title").count()
   .orderBy(col("count").desc())
   .limit(10)
   .show())
```

**Porównanie:**

| Kryterium | Model relacyjny | Apache Spark |
|---|---|---|
| Skala danych | GB do kilku TB na jednym serwerze | TB i PB rozproszone na klastrze |
| Model wykonania | optymalizator i indeksy, jeden serwer | DAG transformacji (leniwych) wykonywany dopiero przy akcji, równolegle na wielu węzłach, w pamięci |
| Struktura danych | stały schemat, dane znormalizowane | dane półstrukturalne i niestrukturalne, schemat przy odczycie (JSON, Parquet, CSV, logi) |
| Spójność | transakcje ACID, dane zawsze aktualne | przetwarzanie wsadowe lub mikro-wsadowe; brak klasycznych transakcji (chyba że Delta Lake) |
| Opóźnienie | milisekundy dla zapytań z indeksem | sekundy do minut (narzut uruchomienia zadań), ale ogromna przepustowość |
| Odporność na awarie | kopie zapasowe, replikacja | odtwarzanie utraconych partycji z historii przekształceń (lineage) |
| Możliwości | SQL, funkcje okna, raporty | Spark SQL, uczenie maszynowe (MLlib, np. ALS do Collaborative Filtering), grafy, strumienie (Structured Streaming z Kafki) |
| Koszt | licencja i mocny serwer | klaster i jego utrzymanie, wyższe kompetencje zespołu |

**Ocena dla Spotify:** przy 350 TB zdarzeń dziennie ranking z całego świata liczony w bazie relacyjnej byłby niewykonalny albo blokowałby bazę transakcyjną. Spark jest tu właściwy, podobnie jak do trenowania rekomendacji. Natomiast pytanie „czy ten użytkownik ma aktywną subskrypcję” albo raport finansowy dla jednej wytwórni należy do bazy relacyjnej: odpowiedź w milisekundach, dane spójne. **Decyzja:** architektura hybrydowa. Baza relacyjna obsługuje transakcje i małe raporty, Spark analizuje historię i trenuje modele, a wyniki trafiają z powrotem do baz serwujących. Spark SQL pozwala przy tym zachować znajomość SQL w zespole.

### Pytanie 42: W jakim celu przeprowadzana jest automatyzacja zadań w bazach danych i co w ramach takich zadań można realizować?

**Cel automatyzacji:**
- powtarzalność: zadanie wykonuje się zawsze tak samo, bez pominiętych kroków;
- mniej błędów ludzkich i mniej pracy administratora;
- wykonywanie zadań poza godzinami szczytu (w nocy, w weekend);
- szybka reakcja na problemy dzięki alertom, zanim zauważy je użytkownik;
- spełnienie wymagań (SLA, RPO, audyt), bo każde wykonanie zostawia ślad w historii.

**Co można automatyzować:**
- kopie zapasowe (pełne, różnicowe, dziennika transakcji) i usuwanie starych kopii;
- utrzymanie indeksów: REORGANIZE przy małej fragmentacji, REBUILD przy dużej;
- aktualizację statystyk (UPDATE STATISTICS), z których korzysta optymalizator;
- sprawdzanie spójności (DBCC CHECKDB);
- archiwizację i czyszczenie danych historycznych (np. przeniesienie starych zamówień do archiwum), przełączanie partycji;
- procesy ETL: nocne ładowanie hurtowni danych, import plików, odświeżanie widoków zmaterializowanych;
- generowanie i wysyłkę raportów;
- replikację (agenci replikacji w SQL Server to zadania SQL Server Agent: Snapshot Agent, Log Reader Agent, Distribution Agent);
- monitorowanie i alerty: wolne miejsce, długie blokady, nieudane logowania, z powiadomieniem przez Database Mail;
- wdrażanie zmian schematu przez migracje w CI/CD (Flyway, Liquibase).

**Narzędzia:**
- MS SQL Server: **SQL Server Agent** (zadania z krokami, harmonogramy, alerty, operatorzy; definicje w bazie msdb) i **Maintenance Plans**;
- Oracle: DBMS_SCHEDULER; PostgreSQL: pg_cron; ogólnie cron i orkiestratory (Apache Airflow);
- w obrębie danych: wyzwalacze i zdarzenia bazy, które automatycznie reagują na zmiany.

**Ocena:** automatyzacja nie może być „ustaw i zapomnij”. Każde zadanie potrzebuje powiadomienia o niepowodzeniu, a zadanie backupu dodatkowo okresowego próbnego odtworzenia. W systemie skali Spotify (setki serwisów, Cassandra wymagająca regularnych napraw i kompakcji) bez automatyzacji utrzymanie baz nie byłoby wykonalne.

### Pytanie 43: Podaj na przykładzie serwisu Spotify - co mogło by się stać gdyby w bazach danych nie było możliwości przeprowadzania transakcji? Określ czym jest transakcja i jak może być ona realizowana. Oceń różne podejścia do tego problemu w systemach relacyjnych i nierelacyjnych.

**Transakcja** to ciąg operacji na bazie traktowany jako jedna niepodzielna całość, spełniający właściwości **ACID**:
- **Atomowość:** wykonują się wszystkie operacje albo żadna;
- **Spójność:** baza przechodzi ze stanu poprawnego do poprawnego (wszystkie ograniczenia spełnione);
- **Izolacja:** współbieżne transakcje nie widzą swoich niezatwierdzonych zmian;
- **Trwałość:** zatwierdzone zmiany przetrwają awarię.

**Co by się stało w Spotify bez transakcji:**
- pobranie opłaty z karty bez aktywacji Premium albo aktywacja bez opłaty, gdy serwer padnie między dwoma zapisami;
- dwie osoby edytujące wspólną playlistę: zmiana jednej nadpisuje zmianę drugiej (utracona modyfikacja);
- dwa urządzenia jednocześnie dodane do trybu offline: oba sprawdzają, że jest 4, oba się dodają, limit 5 urządzeń zostaje przekroczony;
- zliczanie odtworzeń do rozliczeń z wytwórniami: zgubione albo podwójnie policzone zdarzenia, więc błędne wypłaty;
- usunięcie konta (RODO) przerwane w połowie: część danych osobowych zostaje.

**Realizacja:**
- polecenia: BEGIN TRANSACTION, COMMIT, ROLLBACK, punkty zapisu SAVEPOINT (częściowe wycofanie);
- trwałość i atomowość przez **dziennik transakcji** (zapis z wyprzedzeniem, WAL): zmiana trafia do dziennika przed plikiem danych, po awarii serwer powtarza zatwierdzone i wycofuje niezatwierdzone;
- izolacja przez **blokady** (współdzielone i wyłączne, dwufazowe blokowanie) albo **wielowersyjność (MVCC)**; poziomy izolacji READ UNCOMMITTED, READ COMMITTED, REPEATABLE READ, SERIALIZABLE (oraz SNAPSHOT) dopuszczają kolejno mniej anomalii: brudny odczyt, niepowtarzalny odczyt, fantomy; utraconą modyfikację eliminuje blokowanie zapisu;
- w systemie rozproszonym: **protokół dwufazowego zatwierdzania (2PC)** z koordynatorem (MS DTC): faza przygotowania (wszyscy uczestnicy głosują), potem zatwierdzenie u wszystkich albo wycofanie u wszystkich.

**Ocena podejść:**

| Podejście | Gwarancje | Zalety | Wady |
|---|---|---|---|
| Relacyjne (PostgreSQL, SQL Server, Oracle) | pełne ACID dla wielu wierszy i tabel | prosta logika aplikacji, pewność danych | trudniejsze skalowanie poziome; 2PC między węzłami jest wolne i blokuje przy awarii koordynatora |
| Cassandra | atomowość w obrębie partycji, konfigurowalny poziom spójności (ONE, QUORUM, ALL), lekkie transakcje IF NOT EXISTS (Paxos) | ogromna przepustowość zapisu, dostępność przy awariach | brak transakcji między partycjami; spójność ostateczna (BASE), możliwe chwilowo nieaktualne odczyty |
| MongoDB | atomowość pojedynczego dokumentu; transakcje wielodokumentowe od wersji 4.0 | elastyczny model, transakcje gdy są potrzebne | transakcje wielodokumentowe wolniejsze, zachęcają do złego modelu |
| Mikroserwisy: wzorzec Saga | ciąg lokalnych transakcji z akcjami kompensującymi, komunikacja zdarzeniami (Kafka), idempotencja, wzorzec outbox | brak blokad między serwisami, skalowalność | stany pośrednie widoczne dla użytkownika, złożona obsługa błędów |

**Wniosek:** pieniądze, subskrypcje i limity (urządzenia, licencje) wymagają ACID, więc bazy relacyjnej albo transakcji z silną spójnością. Historia odsłuchań i liczniki mogą być ostatecznie spójne, jeśli zdarzenia mają unikalne identyfikatory i przetwarzanie jest idempotentne, bo wtedy ponowne wczytanie z Kafki niczego nie dubluje. Dobór gwarancji do rodzaju danych to właściwa odpowiedź na pytanie o transakcje w skali Spotify.
