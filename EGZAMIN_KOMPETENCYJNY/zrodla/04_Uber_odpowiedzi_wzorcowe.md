# Uber - odpowiedzi wzorcowe

> Odpowiedzi do studium przypadku z pliku 03_Uber_studium_przypadku. Na egzaminie wybiera się jedno pytanie oceniające; tu są opracowane wszystkie trzy.

## Pytania podstawowe

### Pytanie 11: Jakie dane przechowuje Uber i gdzie

| Grupa danych | Przykłady | Gdzie | Dlaczego |
|---|---|---|---|
| konta | pasażerowie, kierowcy, samochody, dokumenty kierowcy | relacyjna | stała struktura, powiązania, spójność |
| przejazdy | trasa, status, cena, czas, kierowca, pasażer | relacyjna | statusy i powiązania z kontami |
| płatności | karta (token), kwota, waluta, status płatności | relacyjna | wymagane transakcje ACID, pieniądze muszą się zgadzać |
| oceny | ocena, komentarz | relacyjna | prosta struktura, powiązana z przejazdem |
| bieżące położenie kierowców | identyfikator kierowcy, współrzędne, czas | NoSQL klucz-wartość | 125 tysięcy zapisów na sekundę, liczy się tylko ostatnia wartość |
| historia zdarzeń | wszystkie pozycje GPS, kliknięcia, anulowania | Hadoop (HDFS) | ogromna ilość danych do analiz, nie do bieżącej obsługi |

**Zasada:** baza relacyjna tam, gdzie potrzebna jest spójność i transakcje (pieniądze, statusy), NoSQL tam, gdzie liczy się szybkość i skala zapisu, Hadoop do analizy historii.

### Pytanie 12: Klucz główny i klucz obcy

- **Klucz główny (PRIMARY KEY)** jednoznacznie identyfikuje wiersz w tabeli. Nie może się powtarzać ani być pusty, np. IdPrzejazdu.
- **Klucz obcy (FOREIGN KEY)** to kolumna, która wskazuje na klucz główny innej tabeli. Baza pilnuje, żeby wskazywany wiersz istniał (integralność referencyjna). Dzięki temu nie powstanie przejazd dla nieistniejącego pasażera.

**Przykład:**

| Tabela | Kolumny |
|---|---|
| Pasazer | IdPasazera (PK), Imie, Email, Telefon |
| Kierowca | IdKierowcy (PK), Imie, NrPrawaJazdy, Ocena |
| Przejazd | IdPrzejazdu (PK), IdPasazera (FK), IdKierowcy (FK), Start, Cel, Status, Cena, DataZamowienia |
| Platnosc | IdPlatnosci (PK), IdPrzejazdu (FK), Kwota, Status |

Jeden pasażer ma wiele przejazdów (związek 1:N), jeden przejazd ma jedną płatność (1:1).

### Pytanie 13: Kafka, Hadoop i Spark

- **Apache Kafka:** kolejka (szyna) zdarzeń. Aplikacje wysyłają do niej zdarzenia (pozycja kierowcy, zamówienie, anulowanie), a inne systemy je odbierają. Dzięki temu nadawca nie musi czekać na odbiorcę, a zdarzenia nie giną, gdy odbiorca chwilowo nie działa.
- **Hadoop (HDFS):** rozproszony system plików do przechowywania bardzo dużych ilości danych na wielu tanich serwerach, każdy blok w kilku kopiach. W Uberze trzyma pełną historię zdarzeń.
- **Apache Spark:** silnik do szybkiego, równoległego przetwarzania dużych danych w pamięci. W Uberze liczy np. w których dzielnicach i godzinach brakuje kierowców, ile średnio czeka pasażer, jak zmienia się popyt.

Razem: Kafka zbiera zdarzenia, Hadoop je przechowuje, Spark je analizuje.

## Pytania sprawdzające

### Pytanie 21: Transakcja i ACID

**Transakcja** to grupa operacji, która wykonuje się w całości albo wcale.

- **Atomowość (A):** wszystkie operacje albo żadna.
- **Spójność (C):** po transakcji dane spełniają wszystkie reguły bazy.
- **Izolacja (I):** równoległe transakcje sobie nie przeszkadzają.
- **Trwałość (D):** zatwierdzona zmiana przetrwa awarię.

**Problem 2:** pobranie opłaty i zmiana statusu przejazdu to dwie operacje. Gdy serwer padnie między nimi, powstaje niezgodność. W transakcji:

```
BEGIN TRANSACTION;
  UPDATE Przejazd SET Status = 'zakonczony' WHERE IdPrzejazdu = 123;
  INSERT INTO Platnosc (IdPrzejazdu, Kwota, Status) VALUES (123, 32.50, 'do_pobrania');
COMMIT;
```

Po awarii przed COMMIT baza wycofa obie zmiany. Samo obciążenie karty odbywa się u zewnętrznego operatora płatności, więc dodatkowo stosuje się unikalny identyfikator płatności (idempotencja): ponowne wysłanie tego samego żądania nie obciąży karty drugi raz, a niezgodności wychwytuje codzienne uzgadnianie z operatorem i automatyczny zwrot.

### Pytanie 22: Indeks i wyszukiwanie kierowców

**Indeks** to dodatkowa struktura (najczęściej B-drzewo), która pozwala znaleźć wiersze bez przeglądania całej tabeli, jak spis treści w książce. Przyspiesza odczyt, ale spowalnia zapis, bo przy każdej zmianie trzeba go zaktualizować.

- **Indeks grupowany:** tabela jest fizycznie posortowana według klucza; jeden na tabelę.
- **Indeks niegrupowany:** osobna struktura z kluczem i wskaźnikiem do wiersza; może być ich wiele.

**Problem 3:** szukanie kierowców „w promieniu 3 km” bez indeksu oznacza liczenie odległości do każdego kierowcy w mieście. Rozwiązanie:

- **indeks przestrzenny** (np. typ geography i SPATIAL INDEX w SQL Server, PostGIS w PostgreSQL) albo podział mapy na komórki (siatka, np. sześciokąty) z indeksem na identyfikatorze komórki; szukamy tylko w komórce pasażera i sąsiednich;
- dodatkowo filtr po statusie „wolny”, żeby nie sprawdzać zajętych kierowców.

### Pytanie 23: Replikacja

**Replikacja** to utrzymywanie kopii tych samych danych na kilku serwerach i automatyczne przenoszenie zmian między nimi.

Do czego:
- **dostępność:** gdy główny serwer padnie, przejmuje replika;
- **wydajność:** odczyty (np. raporty) idą na repliki, a główny serwer obsługuje zapisy;
- **bliskość:** kopia danych w regionie bliżej użytkownika.

Rodzaje (SQL Server): **migawkowa** (okresowa kopia całości), **transakcyjna** (zmiany przesyłane na bieżąco), **scalająca** (zmiany w kilku miejscach, rozstrzyganie konfliktów). Replikacja może być **synchroniczna** (zapis potwierdzony po zapisaniu na replice, brak utraty danych, wolniej) albo **asynchroniczna** (szybciej, ale ostatnie zmiany mogą zginąć przy awarii).

## Pytania analityczne

### Pytanie 31: Podwójne przyjęcie kursu

**Przyczyna:** wyścig (race condition). Obie aplikacje sprawdzają „czy kurs jest wolny” w tej samej chwili, obie widzą „tak” i obie zapisują przyjęcie. Sprawdzenie i zapis to dwie osobne operacje bez blokady.

**Rozwiązanie w bazie:** jedna atomowa instrukcja z warunkiem:

```
UPDATE Przejazd
SET IdKierowcy = @IdKierowcy, Status = 'przyjety'
WHERE IdPrzejazdu = @IdPrzejazdu AND Status = 'zamowiony';
```

Baza blokuje wiersz na czas zmiany, więc tylko pierwsza instrukcja zmieni wiersz. Druga nie znajdzie już statusu „zamowiony” i zwróci 0 zmienionych wierszy; aplikacja drugiego kierowcy pokaże „kurs przyjęty przez innego kierowcę”.

Inne sposoby: blokada przy odczycie (SELECT ... FOR UPDATE), poziom izolacji SERIALIZABLE albo kontrola wersji wiersza (kolumna z numerem wersji sprawdzana przy zapisie).

### Pytanie 32: Raporty obciążają bazę

**Przyczyna:** baza do bieżącej obsługi (OLTP) wykonuje jednocześnie ciężkie raporty (OLAP), które czytają miliony wierszy i blokują zasoby.

**Rozwiązania, od najprostszego:**
1. uruchamiać raporty w nocy, z harmonogramu;
2. kierować raporty na **replikę tylko do odczytu**, a nie na główną bazę;
3. budować **hurtownię danych**: co noc proces ETL kopiuje dane przejazdów i płatności do osobnej bazy analitycznej (schemat gwiazdy: fakt przejazdu, wymiary czas, miasto, kierowca);
4. dla bardzo dużych danych: raporty w Spark na danych z Hadoop.

**Rekomendacja:** replika do odczytu od razu (szybko i tanio), hurtownia danych jako rozwiązanie docelowe.

### Pytanie 33: Kopie zapasowe i awaria centrum danych

**Cele:** ustalić RPO (ile danych wolno stracić) i RTO (jak szybko system ma działać). Dla płatności RPO bliskie zera, RTO kilka minut.

**Kopie zapasowe (baza relacyjna):**
- pełna raz w tygodniu, różnicowa codziennie, kopia dziennika transakcji co kilka minut;
- kopie w innym regionie niż baza (zasada 3-2-1: 3 kopie, 2 nośniki, 1 poza główną lokalizacją);
- regularne próbne odtwarzanie.

**Odporność na awarię regionu (problem 5):**
- replika bazy w drugim centrum danych z automatycznym przełączeniem (failover), żeby po awarii zamawianie działało dalej;
- dla płatności replikacja synchroniczna (brak utraty ostatnich minut), dla reszty asynchroniczna;
- Kafka trzyma zdarzenia przez kilka dni, więc po awarii można je wczytać ponownie.

Replikacja nie zastępuje kopii zapasowej: błędne usunięcie danych od razu trafi też na replikę.

## Pytania oceniające

### Pytanie 41: Wszystkie dane w jednej bazie relacyjnej?

**Za:**
- jedna technologia, prostsza administracja;
- transakcje ACID dla wszystkiego;
- łatwe złączenia i raporty w SQL.

**Przeciw:**
- 125 tysięcy zapisów pozycji na sekundę to bardzo duże obciążenie dla jednej bazy relacyjnej, a każdy zapis ma koszt transakcji, dziennika i indeksów, choć potrzebna jest tylko ostatnia pozycja;
- historia zdarzeń to setki terabajtów, za drogo i za wolno w jednej bazie;
- jedna baza to jeden punkt awarii;
- trudne skalowanie poziome.

**Ocena:** nie. Dla Ubera właściwy jest podział: baza relacyjna dla kont, przejazdów i płatności (tu spójność jest najważniejsza), NoSQL dla bieżących pozycji (tu najważniejsza jest szybkość) i Hadoop ze Sparkiem dla historii i analiz. Każda część danych dostaje narzędzie dobrane do swoich wymagań.

### Pytanie 42: Dynamiczne ceny: baza relacyjna czy przetwarzanie strumieniowe

Cena zależy od tego, ilu jest pasażerów i wolnych kierowców w danej okolicy w ostatnich minutach.

**Baza relacyjna:** zapytanie GROUP BY po strefie i czasie na tabeli zamówień i pozycji. Proste w SQL, ale przy ogromnej liczbie zapisów zapytanie co kilka sekund obciąża bazę, a wynik jest opóźniony.

**Przetwarzanie strumieniowe (Kafka + Spark Structured Streaming):** zdarzenia są liczone na bieżąco w oknach czasowych (np. ostatnie 5 minut dla każdej strefy), bez zapytań do bazy przejazdów. Skaluje się na wiele serwerów i daje wynik w kilka sekund.

**Ocena:** przetwarzanie strumieniowe, bo dane są ciągłym strumieniem, a wynik ma być aktualny. Wynik (mnożnik ceny dla strefy) trafia do szybkiej bazy, z której czyta aplikacja. Sama cena przyjętego kursu zapisuje się w bazie relacyjnej, żeby pasażer zapłacił dokładnie tyle, ile mu pokazano.

### Pytanie 43: Dane osobowe i ich ochrona

**Dane osobowe w Uberze:** imię, telefon, e-mail, historia tras (gdzie mieszka i pracuje), dokładne położenie, dane płatnicze, dokumenty kierowców, oceny.

**Zagrożenia:**
- wyciek bazy (atak, błąd konfiguracji, skradziona kopia zapasowa);
- nadużycie przez pracownika (podglądanie tras znanych osób);
- śledzenie osoby na podstawie historii przejazdów;
- kary z RODO i utrata zaufania.

**Zabezpieczenia w bazie:**
- **minimalne uprawnienia:** role i GRANT tylko na to, co potrzebne; dział obsługi widzi trasę tylko przy zgłoszeniu;
- **szyfrowanie:** danych na dysku (np. TDE), kopii zapasowych i połączeń (TLS); wybrane kolumny szyfrowane osobno;
- **dane kart:** baza trzyma tylko token od operatora płatności, nie numer karty;
- **maskowanie i pseudonimizacja:** analitycy pracują na danych bez imion, a dokładne położenie jest zaokrąglone;
- **audyt:** zapis, kto i kiedy czytał dane osobowe;
- **retencja:** usuwanie albo anonimizacja starych tras, obsługa prawa do usunięcia konta.

**Ocena:** największe ryzyko to historia tras, bo pokazuje życie konkretnej osoby. Dlatego najważniejsze jest ograniczenie dostępu i audyt, a analizy powinny używać danych zanonimizowanych.
