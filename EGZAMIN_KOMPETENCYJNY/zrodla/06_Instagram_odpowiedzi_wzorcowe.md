# Instagram - odpowiedzi wzorcowe

> Odpowiedzi do studium przypadku z pliku 05_Instagram_studium_przypadku. Na egzaminie wybiera się jedno pytanie oceniające; tu są opracowane oba. Kod SQL jest w dialekcie MS SQL Server.

## Jak to wygląda na egzaminie

Na pisanie jest 120 minut, a odpowiedzi jest siedem. Rozsądny podział: 20 minut na przeczytanie przypadku, po 12 minut na odpowiedź i kwadrans na sprawdzenie. Potem komisja wybiera jedno lub dwa pytania i rozmawia o nich.

Każdy poziom sprawdza coś innego:

| Poziom | Co trzeba pokazać | Jak zbudować odpowiedź |
|---|---|---|
| Podstawowy (11, 12) | rozumiesz pojęcie i przypadek | definicja, potem przykład z Instagrama |
| Sprawdzający (21, 22) | umiesz użyć teorii | jak to działa, kod, który problem rozwiązuje |
| Analityczny (31, 32) | znajdujesz przyczynę i ograniczenia | przyczyna, rozwiązanie, koszt rozwiązania |
| Oceniający (41, 42) | umiesz wybrać i obronić wybór | za, przeciw, decyzja, kiedy zmienisz zdanie |

W każdej odpowiedzi niżej pierwszy akapit to wersja na rozmowę: dwa lub trzy zdania, od których warto zacząć. Na końcu stoi pytanie, o które komisja może dopytać.

## Pytania podstawowe

### Pytanie 11: Zalety i wady relacyjnej bazy danych. Dlaczego obok PostgreSQL działa Cassandra?

**W skrócie:** baza relacyjna pilnuje poprawności danych i powiązań między nimi, dlatego Instagram trzyma w niej konta, posty i komentarze. Trudniej ją rozłożyć na wiele serwerów. Dane, których jest bardzo dużo i które czyta się zawsze w ten sam prosty sposób, na przykład feed, trafiły więc do Cassandry.

**Zalety na przykładzie Instagrama:**

- **Transakcje.** Zapis polubienia i zmiana licznika wykonują się razem albo wcale.
- **Integralność.** Klucz obcy nie pozwoli dodać komentarza do nieistniejącego posta. Ograniczenie UNIQUE nie pozwoli dwóm osobom zająć tej samej nazwy.
- **SQL i złączenia.** Jednym zapytaniem można pobrać komentarze razem z nazwami autorów, także w sposób, którego nikt nie przewidział przy projektowaniu.
- **Brak powtórzeń.** Nazwa użytkownika jest zapisana raz. Po zmianie widać ją od razu przy wszystkich komentarzach.
- **Dojrzałość.** Są sprawdzone kopie zapasowe, replikacja i narzędzia. W 2011 roku zespół porównał PostgreSQL z bazami NoSQL i został przy PostgreSQL.

**Wady na przykładzie Instagrama:**

- **Trudne skalowanie poziome.** Dane trzeba samemu podzielić na wiele serwerów, a wtedy znikają proste złączenia i transakcje między nimi (problem 2).
- **Koszt zapisu.** Każdy zapis to dziennik transakcji, blokady i aktualizacja indeksów. Przy wpisie na każdym feedzie to dużo pracy.
- **Sztywny schemat.** Dodanie kolumny do bardzo dużej tabeli trzeba zaplanować.
- **Złe miejsce na pliki.** Zdjęcia i filmy leżą w magazynie plików, a baza trzyma tylko ich adres.

**Co gdzie trzymać:**

| Dane | Gdzie | Dlaczego |
|---|---|---|
| konta, posty, komentarze, polubienia | PostgreSQL | powiązania, unikalność, transakcje |
| feed, skrzynka wiadomości | Cassandra | bardzo dużo zapisów, odczyt zawsze po jednym kluczu |
| liczniki i często czytane posty | Memcached | odczyt z RAM-u; dane można odtworzyć z bazy |
| zdjęcia i filmy | magazyn plików i CDN | duże pliki, blisko użytkownika |

**Komisja może dopytać:** *Co się traci, przechodząc na Cassandrę?* Nie ma złączeń ani kluczy obcych. Tabelę projektuje się pod jedno konkretne zapytanie, więc te same dane bywają zapisane kilka razy. Odczyt może też przez chwilę zwrócić starszą wersję danych.

### Pytanie 12: Relacyjny model danych i tabele dla Instagrama

**W skrócie:** w modelu relacyjnym dane leżą w tabelach, a tabele łączą się przez klucze. Klucz główny wskazuje jeden wiersz, a klucz obcy wskazuje wiersz w innej tabeli. Obserwowanie i polubienia to związki wiele do wielu, więc potrzebują własnych tabel.

**Pojęcia:**

- **Relacja (tabela)** opisuje jeden rodzaj rzeczy, na przykład posty. **Krotka (wiersz)** to jeden post, a **atrybut (kolumna)** to jedna jego cecha.
- **Klucz główny (PK)** jednoznacznie wskazuje wiersz. Nie może się powtórzyć ani być pusty.
- **Klucz obcy (FK)** wskazuje klucz główny innej tabeli albo tej samej. Baza pilnuje, żeby wskazany wiersz istniał.
- **Normalizacja** to taki podział na tabele, żeby każdy fakt był zapisany raz.

Model zaproponował E. F. Codd w 1970 roku.

![Tabele Instagrama i związki między nimi](img/instagram_tabele.svg)

**Związki:**

- Użytkownik i post: **1:N**. Jeden użytkownik ma wiele postów, a post ma jednego autora.
- Użytkownik i polubiony post: **M:N**, przez tabelę Polubienie.
- Użytkownik i użytkownik: **M:N**, przez tabelę Obserwacja. Oba klucze obce wskazują tę samą tabelę Uzytkownik.
- Post i komentarz: **1:N**.

**Klucz złożony pilnuje reguły biznesowej.** Kluczem głównym tabeli Polubienie jest para (IdPostu, IdUzytkownika). Ta sama para nie może wystąpić dwa razy, więc nikt nie polubi tego samego posta dwukrotnie:

```sql
CREATE TABLE Polubienie (
    IdPostu       BIGINT    NOT NULL REFERENCES Post(IdPostu),
    IdUzytkownika BIGINT    NOT NULL REFERENCES Uzytkownik(IdUzytkownika),
    DataDodania   DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    PRIMARY KEY (IdPostu, IdUzytkownika)
);
```

**Komisja może dopytać:** *Kolumna LiczbaPolubien w tabeli Post powtarza coś, co da się policzyć. Czy to błąd?* To świadoma **denormalizacja**. Łamie zasadę „każdy fakt raz”, ale zamienia liczenie wielu wierszy w odczyt jednego. Ceną jest pilnowanie zgodności, o czym mówi pytanie 22.

## Pytania sprawdzające

### Pytanie 21: Indeks grupowany i niegrupowany. Jaki indeks przyspieszy profil?

**W skrócie:** indeks grupowany układa całą tabelę według klucza, więc może być tylko jeden. Indeks niegrupowany to osobna struktura, która wskazuje wiersze, więc może być ich wiele. Wolny profil naprawi indeks niegrupowany na autorze i dacie posta.

| Cecha | Grupowany | Niegrupowany |
|---|---|---|
| Co leży w liściach drzewa | całe wiersze tabeli | klucz indeksu i wskaźnik do wiersza |
| Ile na tabelę | jeden | wiele |
| Porównanie z książką | strony ułożone według numerów | skorowidz na końcu |
| Najlepszy do | odczytu zakresu i całych wierszy | wyszukiwania po innych kolumnach |
| Koszt | wstawianie w środek dzieli strony | każdy zapis aktualizuje też indeks |

Oba mają zwykle strukturę **B-drzewa**. Baza schodzi od korzenia do liścia w kilku krokach, zamiast czytać całą tabelę.

**Problem 5.** Profil pobiera 20 najnowszych postów jednego autora:

```sql
SELECT TOP 20 IdPostu, AdresPliku, DataDodania
FROM Post
WHERE IdAutora = 123
ORDER BY DataDodania DESC;
```

Tabela jest ułożona według IdPostu, więc bez indeksu na autorze baza czyta wszystkie posty i sortuje znalezione. Pomaga indeks:

```sql
CREATE NONCLUSTERED INDEX IX_Post_Autor_Data
ON Post (IdAutora, DataDodania DESC)
INCLUDE (AdresPliku);
```

- **Kolejność kolumn ma znaczenie.** Najpierw autor, bo szukamy po równości. Potem data, bo według niej sortujemy. Posty jednego autora leżą wtedy obok siebie, już posortowane, i baza bierze pierwsze 20.
- **INCLUDE** dokłada adres pliku do liści. Indeks zawiera wszystko, czego chce zapytanie, więc baza nie sięga do tabeli. To **indeks pokrywający**.
- **Kolumny LiczbaPolubien tu nie dodaję.** Zmienia się przy każdym polubieniu, więc każde polubienie aktualizowałoby też indeks.

Sprawdzam to w planie wykonania: zamiast Clustered Index Scan powinien pojawić się Index Seek.

**Komisja może dopytać:** *Dlaczego nie założyć indeksu na każdej kolumnie?* Bo każdy INSERT i DELETE aktualizuje wszystkie indeksy, a UPDATE te, których kolumny zmienia. Indeksy zajmują też miejsce na dysku i w pamięci. Zakłada się je pod zapytania, które naprawdę są wykonywane.

### Pytanie 22: Transakcja i ACID na przykładzie polubienia

**W skrócie:** transakcja to grupa operacji, która wykonuje się w całości albo wcale. Polubienie to dwie operacje: zapis, kto polubił, i zwiększenie licznika. Bez transakcji awaria między nimi zostawiłaby licznik niezgodny z listą polubień.

```sql
SET XACT_ABORT ON;
BEGIN TRANSACTION;
    INSERT INTO Polubienie (IdPostu, IdUzytkownika) VALUES (555, 123);
    UPDATE Post SET LiczbaPolubien = LiczbaPolubien + 1 WHERE IdPostu = 555;
COMMIT;
```

`SET XACT_ABORT ON` sprawia, że błąd w dowolnej instrukcji wycofuje całą transakcję.

| Właściwość | Znaczenie | W tym przykładzie |
|---|---|---|
| Atomowość (A) | wszystko albo nic | nie ma polubienia bez zmiany licznika |
| Spójność (C) | dane zawsze spełniają reguły bazy | drugie polubienie tej samej osoby łamie klucz główny, więc licznik też nie wzrośnie |
| Izolacja (I) | równoległe transakcje sobie nie przeszkadzają | dwie osoby lubią post naraz i licznik rośnie o 2 |
| Trwałość (D) | zatwierdzona zmiana przetrwa awarię | po COMMIT polubienie odtworzy się z dziennika transakcji |

**Dlaczego `LiczbaPolubien + 1` w bazie, a nie w aplikacji?** Załóżmy, że dwa serwery odczytają wartość 100, oba dodadzą 1 i oba zapiszą 101. Jedno polubienie zginie. To **utracona modyfikacja**. Instrukcja UPDATE czyta i zapisuje w jednym kroku, a baza blokuje wiersz, więc druga transakcja poczeka i zapisze 102.

Instagram zrobił podobnie. W 2015 roku opisał, że licznik leży w tej samej bazie co lista polubień i oba zapisy są w jednej transakcji.

**Komisja może dopytać:** *A cofnięcie polubienia?* Też transakcja: DELETE i zmniejszenie licznika. Licznik wolno zmniejszyć tylko wtedy, gdy DELETE rzeczywiście usunął wiersz (`@@ROWCOUNT = 1`). Inaczej podwójne kliknięcie odejmie dwa.

## Pytania analityczne

### Pytanie 31: Zdjęcie gwiazdy spowalnia cały serwis

**W skrócie:** przyczyną nie jest sama liczba polubień, tylko to, że każde z nich kazało bazie policzyć wszystkie od nowa. Rozwiązanie ma dwie części: gotowy licznik w bazie zamiast liczenia oraz pamięć podręczna, która po unieważnieniu wpuszcza do bazy tylko jeden serwer.

**Przyczyna krok po kroku:**

1. Ktoś lubi zdjęcie, więc licznik w pamięci podręcznej jest nieaktualny i zostaje usunięty.
2. W tej samej chwili zdjęcie ogląda tysiące osób. Ich serwery nie znajdują licznika w pamięci.
3. Wszystkie naraz wysyłają do bazy `SELECT COUNT(*)`. To zjawisko nazywa się **thundering herd**, czyli pędzące stado.
4. Przy milionach polubień jedno liczenie trwa setki milisekund. Zanim się skończy, przychodzi następne polubienie i wszystko zaczyna się od nowa.
5. Baza jest zajęta liczeniem, więc zwalniają też zapytania osób, które Biebera nie obserwują.

**Rozwiązanie 1: licznik w bazie.** Kolumna LiczbaPolubien w tabeli Post, zmieniana w transakcji z pytania 22. Odczyt to jeden wiersz znaleziony po kluczu, bez względu na to, czy polubień jest dziesięć, czy dziesięć milionów.

**Rozwiązanie 2: dzierżawa w pamięci podręcznej (memcache lease).** To mechanizm z wersji Memcached używanej w Facebooku. Gdy licznika nie ma, pamięć podręczna pozwala pobrać go z bazy tylko jednemu serwerowi. Pozostałe dostają na chwilę poprzednią wartość albo czekają. Do bazy idzie jedno zapytanie zamiast tysięcy. Oba rozwiązania Instagram opisał w 2015 roku.

**Co zostaje do rozwiązania.** Licznik to teraz jeden wiersz, a każde polubienie blokuje go na czas zapisu. Przy bardzo popularnym poście polubienia ustawiają się do niego w kolejce. Możliwości:

| Sposób | Zaleta | Wada |
|---|---|---|
| jeden licznik w wierszu posta | prosty i zawsze zgodny | kolejka do jednego wiersza |
| licznik podzielony na 16 wierszy, zapis do losowego | do 16 zapisów naraz | odczyt sumuje 16 wierszy |
| polubienia do kolejki, licznik zmieniany co sekundę | najmniej zapisów | liczba spóźnia się o sekundę |
| wyzwalacz, który sam zmienia licznik | żadna aplikacja nie pominie licznika | ta sama kolejka do wiersza, logika ukryta w bazie |

**Rekomendacja:** licznik w wierszu i dzierżawa dla wszystkich postów, a dla najpopularniejszych zbieranie polubień w kolejce. Nikt nie zauważy, że przy zdjęciu gwiazdy widzi liczbę sprzed sekundy. Lista osób, które polubiły post, musi być dokładna, ale licznik może się chwilę spóźnić.

**Komisja może dopytać:** *Czy wystarczy kupić mocniejszy serwer?* Na krótko. Koszt liczenia rośnie razem z liczbą polubień i z liczbą oglądających, więc następna gwiazda znów zatrzyma system. Trzeba usunąć zbędną pracę, a nie wykonywać ją szybciej.

### Pytanie 32: Jak rozłożyć bazę na wiele serwerów i centrów danych

**W skrócie:** dane dzielę między serwery według użytkownika, bo jeden serwer ich nie pomieści. Każdą część kopiuję na serwery w innych centrach danych, żeby przetrwać awarię. Podział rozwiązuje problem pojemności, a replikacja problem awarii, więc potrzebne są oba.

**1. Podział danych, czyli fragmentacja pozioma (sharding).** Każdy serwer trzyma te same tabele, ale inne wiersze. Zespół Instagrama zrobił to tak:

- Utworzył kilka tysięcy **logicznych części**, a każdą przypisał do jednego z niewielu serwerów. Numer części wynika z użytkownika, na przykład `IdUzytkownika % 2000`.
- Gdy serwer się zapełnia, przenosi się z niego całe części na nowy. Numer części się nie zmienia, więc nie trzeba przeliczać wszystkich danych.
- Posty jednego autora leżą w jednej części, więc profil czyta się z jednego serwera.

**2. Unikalne klucze bez wspólnego licznika.** Autonumeracja działa w obrębie jednej bazy. Instagram składa więc 64-bitowy identyfikator z trzech kawałków:

![Budowa identyfikatora w Instagramie](img/instagram_id.svg)

Dwa serwery nie nadadzą tego samego numeru, bo mają różne numery części. Czas stoi na początku, więc sortowanie po identyfikatorze to sortowanie po dacie. Z samego identyfikatora widać też, na którym serwerze szukać wiersza.

**3. Replikacja, czyli kopie (problem 4).** Każda część ma serwer główny, który przyjmuje zapisy, i repliki w innych centrach, które obsługują odczyty. Odczytów jest znacznie więcej niż zapisów. Gdy centrum przestaje działać, jedna z replik zostaje serwerem głównym.

| Replikacja | Zapis | Awaria serwera głównego |
|---|---|---|
| synchroniczna | wolniejszy, czeka na potwierdzenie repliki | zatwierdzone dane nie giną |
| asynchroniczna | szybki | mogą zginąć ostatnie zmiany |

Między odległymi centrami wybieram asynchroniczną, bo każdy zapis czekałby na drogę w obie strony. Instagram podaje opóźnienie sieci między swoimi centrami: około 60 ms.

**4. Świeża pamięć podręczna w każdym regionie (problem 3).** Serwer zapisuje do bazy komentarz i razem z nim informację „unieważnij ten wpis w pamięci”. Obie rzeczy docierają do drugiego regionu tą samą replikacją. Tam osobny proces czyta informację i usuwa stary wpis, a następny odczyt bierze komentarz z lokalnej repliki.

**Cena takiego rozwiązania:**

- Złączenie danych z różnych części wykonuje aplikacja, nie baza.
- Transakcja obejmująca dwie części wymaga **zatwierdzania dwufazowego (2PC)**, które jest wolne i blokuje dane, gdy zawiedzie koordynator. Dlatego polubienie i licznik posta trzymam w tej samej części.
- Część z kontem gwiazdy jest obciążona bardziej niż inne.
- Replika bywa spóźniona, więc użytkownik może przez chwilę nie widzieć nowego komentarza. Według **twierdzenia CAP** przy przerwanej łączności między centrami trzeba wybrać spójność albo dostępność. Dla komentarzy wybieram dostępność, dla zmiany hasła spójność.

**Alternatywy:**

| Rozwiązanie | Co daje | Czego brakuje |
|---|---|---|
| Cassandra | sama dzieli i kopiuje dane, nie ma serwera głównego | złączeń, kluczy obcych, transakcji na wielu częściach |
| MongoDB | wbudowany podział i repliki, elastyczne dokumenty | kluczy obcych; transakcje na wielu dokumentach są wolniejsze |
| NewSQL (Google Spanner, CockroachDB) | SQL, transakcje ACID i automatyczny podział | zapis wolniejszy, bo serwery uzgadniają każdą zmianę |

**Rekomendacja:** podzielona baza relacyjna dla kont, postów i polubień, a Cassandra dla feedu i skrzynki wiadomości. Nowy system bez istniejących danych mógłby zacząć od NewSQL i nie pisać podziału samodzielnie.

**Komisja może dopytać:** *Czy replika zastępuje kopię zapasową?* Nie. Błędne polecenie DELETE po chwili wykona się też na replice. Potrzebna jest osobna kopia: pełna, różnicowa i kopia dziennika transakcji, trzymana w innym miejscu i regularnie odtwarzana na próbę.

## Pytania oceniające

### Pytanie 41: Feed przygotowany wcześniej czy składany przy otwarciu

**W skrócie:** wybieram rozwiązanie mieszane. Posty zwykłych kont dopisuję do feedów od razu, bo to kilkaset zapisów, a odczyt jest potem szybki. Posty gwiazd dołączam dopiero przy otwarciu aplikacji, bo jeden post oznaczałby sto milionów zapisów.

![Dwa sposoby przygotowania feedu](img/instagram_feed.svg)

| Kryterium | Przy zapisie | Przy odczycie |
|---|---|---|
| Otwarcie aplikacji | szybkie, lista jest gotowa | wolniejsze, trzeba zebrać posty wszystkich obserwowanych |
| Dodanie posta przez zwykłe konto (500 obserwujących) | 500 zapisów | 1 zapis |
| Dodanie posta przez gwiazdę (100 mln obserwujących) | 100 mln zapisów | 1 zapis |
| Miejsce na dysku | ten sam wpis w wielu feedach | jeden wpis |
| Osoby, które nie otwierają aplikacji | praca na darmo | brak kosztu |
| Usunięcie posta lub koniec obserwowania | trzeba poprawić wiele feedów | nic do poprawiania |

**Ocena.** Aplikację otwiera się znacznie częściej, niż dodaje posty, więc opłaca się przygotować listę wcześniej. Ten argument przestaje działać przy gwiazdach. Nawet przy milionie zapisów na sekundę jeden taki post zajmowałby system przez 100 sekund, a część obserwujących zobaczyłaby go dużo później niż inni.

**Decyzja:**

1. Konta do ustalonego progu, na przykład 100 tysięcy obserwujących: proces w tle dopisuje identyfikator posta do feedów w Cassandrze.
2. Konta powyżej progu: post zapisuje się raz. Przy otwarciu aplikacji serwer dołącza najnowsze posty obserwowanych gwiazd, które i tak leżą w pamięci podręcznej.
3. Osoby nieaktywne od miesiąca: feedu nie przygotowuję, składam go przy powrocie.
4. Feed przechowuje tylko identyfikatory postów. Treść i liczbę polubień serwer pobiera osobno, więc po zmianie opisu nie trzeba poprawiać feedów.

**Wady tej decyzji:** są dwie ścieżki zamiast jednej, więc kod i testy są trudniejsze. Próg trzeba dobrać pomiarem czasu otwarcia feedu i długości kolejki zadań.

**Kiedy wybrałbym inaczej.** W małej aplikacji składałbym feed przy odczycie, jednym zapytaniem SQL. To najprostsze rozwiązanie i wystarczy, dopóki pomiary nie pokażą, że jest za wolne.

**Komisja może dopytać:** *Feed od 2016 roku układa algorytm. Czy przygotowana lista ma jeszcze sens?* Tak. Lista zawiera kandydatów, a model ustala ich kolejność przy otwarciu aplikacji.

### Pytanie 42: Raport o hashtagach w bazie relacyjnej i w Apache Spark

**W skrócie:** dla małej skali wystarczy zapytanie SQL na replice. Przy skali Instagrama wybieram Spark, bo dzieli pracę między wiele serwerów i nie dotyka bazy, z której korzysta aplikacja. Gotowy wynik zapisuję z powrotem w bazie relacyjnej.

Raport: 10 hashtagów użytych w największej liczbie postów w Polsce w ostatnich 7 dniach. Dla wszystkich krajów naraz trzeba dodatkowo grupować po kraju.

**Baza relacyjna** (tabele Hashtag i PostHashtag oraz kolumna Kraj w tabeli Post):

```sql
SELECT TOP 10 h.Nazwa, COUNT(*) AS LiczbaPostow
FROM Post p
JOIN PostHashtag ph ON ph.IdPostu = p.IdPostu
JOIN Hashtag h ON h.IdHashtagu = ph.IdHashtagu
WHERE p.Kraj = 'PL'
  AND p.DataDodania >= DATEADD(DAY, -7, SYSDATETIME())
GROUP BY h.Nazwa
ORDER BY LiczbaPostow DESC;
```

**Apache Spark** (posty zapisane jako pliki Parquet, hashtagi jako lista w poście):

```python
from pyspark.sql.functions import col, current_timestamp, explode, expr

posts = spark.read.parquet("hdfs:///instagram/posts")
(posts
    .filter(col("country") == "PL")
    .filter(col("created_at") >= current_timestamp() - expr("INTERVAL 7 DAYS"))
    .select(explode("hashtags").alias("hashtag"))
    .groupBy("hashtag").count()
    .orderBy(col("count").desc())
    .limit(10)
    .show())
```

Spark nie liczy niczego aż do `show()`. Dopiero wtedy układa plan i rozdziela go na wiele maszyn. Każda liczy swój kawałek plików, a na końcu wyniki są łączone.

| Kryterium | Baza relacyjna | Apache Spark |
|---|---|---|
| Ilość danych | tyle, ile obsłuży jeden serwer | terabajty i więcej, na wielu serwerach |
| Czas odpowiedzi | milisekundy przy dobrym indeksie | od sekund do godzin |
| Wpływ na aplikację | obciąża tę samą bazę, chyba że użyję repliki | żaden, czyta osobne pliki |
| Aktualność | stan bieżący | stan z ostatniego zrzutu danych |
| Dane podzielone na części | trzeba pytać każdą część i scalać wyniki | jedno zadanie czyta wszystkie pliki |
| Awaria w trakcie | zapytanie trzeba powtórzyć | Spark powtarza tylko utracony fragment |
| Koszt | prosty, jeśli baza już działa | klaster i osoby, które umieją go utrzymać |

**Decyzja:** Spark, uruchamiany z harmonogramu raz w tygodniu. Przemawiają za nim trzy fakty z przypadku:

- Dane Instagrama są podzielone między wiele serwerów PostgreSQL, więc jedno zapytanie SQL i tak ich nie obejmie.
- Raport jest cotygodniowy, więc kilkanaście minut liczenia nikomu nie przeszkadza.
- Te same pliki przydadzą się do uczenia modeli rekomendacji.

Wynik to 10 wierszy na kraj. Zapisuję go w małej tabeli w bazie relacyjnej, skąd dział marketingu odczyta go od razu.

**Kiedy wybrałbym inaczej.** Gdyby dane mieściły się na jednym serwerze, uruchomiłbym to samo zapytanie SQL w nocy na replice. Klaster do jednego raportu byłby droższy niż korzyść.

**Komisja może dopytać:** *A gdyby popularne hashtagi miały być widoczne na żywo?* Wtedy zamiast raportu z plików potrzebne jest przetwarzanie strumieniowe. Zdarzenia płyną przez Apache Kafka, a Spark Structured Streaming liczy je w oknach czasowych, na przykład z ostatnich 10 minut.
