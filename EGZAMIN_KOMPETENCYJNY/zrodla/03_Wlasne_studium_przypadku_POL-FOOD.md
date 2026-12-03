# Studium przypadku: Hurtownia POL-FOOD - rozproszone dane w firmie, która rośnie szybciej niż jej systemy

| Pole | Wartość |
|---|---|
| Autor | Mateusz Mróz (251190) |
| Kierunek / specjalność | Informatyka / Eksploracja, analiza i bazy danych |
| Poziom studiów | studia I stopnia |
| Czas | 120 min na przygotowanie, 10-15 min rozmowy z komisją |
| Forma | opis przypadku, 4 poziomy pytań (podstawowe, sprawdzające, analityczne, oceniające - jedno do wyboru) |

> Przypadek jest fikcyjny. Firma, liczby i zdarzenia zostały wymyślone na potrzeby egzaminu; architekturę oparto na projekcie z przedmiotu Rozproszone Bazy Danych (Hurtownia POL-FOOD, MS SQL Server i Oracle).

## Część I - Opis przypadku

### Wprowadzenie

POL-FOOD sp. z o.o. powstała w 2009 roku w Łodzi jako rodzinna hurtownia konserw i makaronów obsługująca kilkanaście sklepów osiedlowych. Założyciel, były kierownik magazynu, przez pierwsze lata prowadził ewidencję w arkuszach Excel, a przedstawiciele handlowi zapisywali zamówienia w zeszytach. Dziś firma zatrudnia 140 osób, ma katalog 6 200 produktów od 85 dostawców (konserwy, makarony, oleje, przyprawy, mrożonki) i obsługuje około 2 300 klientów w trzech segmentach: sklepy detaliczne, restauracje i stołówki. Dziennie przyjmuje około 1 800 zamówień, a w grudniu nawet trzy razy więcej. Zarząd planuje w 2027 roku otworzyć drugi magazyn w Ostrawie i wejść na rynek czeski.

### Obecna architektura

System informatyczny rósł razem z firmą, warstwami:

- **Centrala** (Łódź, MS SQL Server, baza HurtowniaCentrala): katalog produktów, hierarchia kategorii, dostawcy i cenniki. Cenniki dostawców przychodzą jako pliki Excel i są wczytywane przez serwer połączony (OPENROWSET) raz dziennie, ręcznie, przez pracownicę działu zakupów.
- **Magazyn** (MS SQL Server, osobna instancja, baza HurtowniaMagazyn): partie towaru z datą przydatności, stany, rezerwacje. Wydawanie odbywa się według zasady **FEFO** (First Expired First Out: najpierw partia o najkrótszej dacie przydatności). Katalog produktów trafia do magazynu przez **replikację transakcyjną** z centrali.
- **Sprzedaż, archiwum i finanse** (Oracle Database, trzy schematy: SPRZEDAZ, ARCHIWUM, FINANSE): klienci, zamówienia, faktury i płatności. Schemat SPRZEDAZ łączy się z ARCHIWUM publicznym łączem bazodanowym (database link), a z FINANSE prywatnym, dostępnym tylko dla uprawnionych.
- **Zatwierdzenie zamówienia** to procedura w centrali, która w jednej **transakcji rozproszonej** (koordynator MS DTC, dwufazowe zatwierdzanie) zmienia status zamówienia w Oracle i rezerwuje partie w magazynie.
- **Przedstawiciele handlowi** (32 osoby) pracują w terenie na laptopach z lokalną bazą **Microsoft Access**, bo w wielu sklepach na wsi nie ma zasięgu. Wieczorem kopiują plik na serwer, a dział sprzedaży przepisuje część danych ręcznie.

### Nowy projekt: czujniki w chłodniach

Magazyn jest podzielony na strefy temperaturowe: suchy magazyn, chłodnia (0-4°C) i mroźnia (poniżej -18°C). Zasady **HACCP** wymagają dokumentowania temperatury. Do tej pory pracownik wpisywał odczyt z termometru dwa razy na dobę. W marcu 2026 firma zamontowała 240 czujników, z których każdy wysyła odczyt co 10 sekund (około 2 mln odczytów na dobę). Dostawca czujników zapisuje je do tabeli w bazie magazynowej, jednym INSERT na odczyt. Od tego czasu kierownik IT zauważył, że baza magazynowa urosła o 60 GB, a nocny backup trwa trzy razy dłużej.

### Zdarzenia z ostatniego kwartału

1. **Podwójna rezerwacja.** 14 października dwóch handlowców w tej samej minucie zatwierdziło zamówienia na ostatnie 40 kartonów pomidorów z jednej partii. Oba zamówienia dostały potwierdzenie, a jedna restauracja nie dostała towaru. Programista wyjaśnił, że procedura najpierw sprawdza stan (SELECT), a potem zapisuje rezerwację (INSERT), „bo tak było szybciej”.
2. **Awaria serwera magazynu.** 3 listopada uszkodził się kontroler macierzy dyskowej. Ostatni pełny backup pochodził sprzed trzech dni, a bazy działały w modelu odzyskiwania SIMPLE. Utracono rezerwacje i przyjęcia z prawie trzech dni; magazyn przez dwa dni pracował na wydrukach. Backup leżał na drugim dysku tego samego serwera i na szczęście przetrwał.
3. **Raport, który zatrzymuje sprzedaż.** Dyrektor handlowa codziennie o 10:00 uruchamia raport sprzedaży „według segmentu, regionu i miesiąca za trzy lata”. Raport czyta schematy SPRZEDAZ i ARCHIWUM przez łącze bazodanowe i trwa około 40 minut. W tym czasie zatwierdzanie zamówień zwalnia, a kilka razy transakcje rozproszone zakończyły się przekroczeniem limitu czasu.
4. **Stare ceny.** Klienci reklamują faktury, na których jest cena sprzed zmiany cennika. Okazało się, że replikacja do magazynu miała kilkugodzinne opóźnienie po awarii agenta dystrybucji, a pracownica zakupów w tym tygodniu była na urlopie i nikt nie wczytał nowego cennika.
5. **Chwilowe przekroczenie temperatury.** W nocy z 20 na 21 listopada drzwi mroźni były niedomknięte przez 50 minut. Czujniki to zarejestrowały, ale nikt nie dostał powiadomienia; problem wyszedł rano przy przeglądzie wykresu. Trzy partie lodów trzeba było zutylizować, a sanepid poprosił o pełną historię temperatur z ostatniego roku.

### Głosy w firmie

- **Prezes:** „Słyszałem, że firmy przenoszą wszystko do jednej bazy NoSQL w chmurze, np. MongoDB. Może tak zrobimy i zapomnimy o tych Oraclach i SQL Serverach?”
- **Kierownik IT:** „Mamy dwie osoby w IT. Licencja Oracle kosztuje nas dużo, ale aplikacja finansowa jest pisana pod Oracle i działa. Najbardziej boję się kolejnej awarii.”
- **Dyrektor handlowa:** „Potrzebuję raportów, które nie blokują ludzi. I chcę wiedzieć, ile sprzedaliśmy wczoraj, a nie za tydzień.”
- **Kierownik magazynu:** „Czeski magazyn ma mieć swój system, bo tam będzie inny internet i inne godziny pracy, ale towar musi być wspólny.”
- **Handlowiec:** „Aplikacja w Accessie jest powolna, ale działa bez zasięgu. Nowa też musi.”

## Część II - Arkusz pytań

### Pytania podstawowe

- **Pytanie 11:** Zidentyfikuj główne problemy POL-FOOD związane z danymi. Które wynikają z architektury systemu, a które z procesów i organizacji pracy?
- **Pytanie 12:** Wyjaśnij pojęcie rozproszonej bazy danych i rodzaje przezroczystości (transparentności). Pokaż je na przykładzie POL-FOOD.
- **Pytanie 13:** Które dane POL-FOOD powinny być przechowywane w relacyjnej bazie danych, a które w innym typie systemu (szeregi czasowe, Big Data, baza dokumentowa)? Uzasadnij.

### Pytania sprawdzające

- **Pytanie 21:** Czym jest transakcja rozproszona i protokół dwufazowego zatwierdzania (2PC)? Opisz, jak przebiega zatwierdzenie zamówienia w POL-FOOD i co się stanie, gdy serwer magazynu nie odpowie.
- **Pytanie 22:** Porównaj replikację migawkową, transakcyjną i scalającą. Którą zastosować dla katalogu produktów, a którą dla aplikacji przedstawicieli pracujących bez zasięgu?
- **Pytanie 23:** Wyjaśnij poziomy izolacji transakcji i anomalie współbieżności. Jaka anomalia wystąpiła w zdarzeniu 1 i jak jej zapobiec?

### Pytania analityczne

- **Pytanie 31:** Zaproponuj strategię kopii zapasowych i odtwarzania dla POL-FOOD (z RPO i RTO), która nie dopuści do powtórki zdarzenia 2.
- **Pytanie 32:** Przeanalizuj przyczyny problemu z raportem (zdarzenie 3) i zaproponuj rozwiązania, od najtańszego do najbardziej kompleksowego.
- **Pytanie 33:** Zaprojektuj zbieranie, przechowywanie i analizę danych z czujników temperatury tak, aby spełnić wymagania HACCP i uniknąć zdarzenia 5. Wskaż ograniczenia rozwiązania.

### Pytania oceniające - do wyboru jedno z następujących pytań

- **Pytanie 41:** Oceń pomysł prezesa: przeniesienie wszystkich danych POL-FOOD do jednej bazy MongoDB w chmurze. Podejmij decyzję i ją uzasadnij.
- **Pytanie 42:** Przy otwarciu magazynu w Ostrawie: jedna centralna baza czy fragmentacja danych według kraju? Zaprojektuj rozwiązanie i oceń jego koszty i ryzyka.
- **Pytanie 43:** Reguły FEFO, stref temperaturowych i zamrażania ceny można wymuszać w bazie danych (ograniczenia, wyzwalacze, procedury) albo w aplikacji. Oceń oba podejścia i zaproponuj podział odpowiedzialności.

## Część III - Odpowiedzi wzorcowe

### Pytanie 11: Główne problemy związane z danymi

**Problemy architektoniczne:**
- **wiele silników i ręczne integracje:** Excel, Access, dwa SQL Servery i Oracle; część danych przepływa ręcznie (cenniki, zamówienia handlowców), więc dane się rozjeżdżają (zdarzenie 4);
- **brak kontroli współbieżności w rezerwacji:** sprawdzenie stanu i zapis rezerwacji nie są jedną operacją z właściwą blokadą (zdarzenie 1);
- **mieszanie obciążeń:** raport analityczny z trzech lat działa na tych samych bazach co transakcje (OLTP i OLAP razem), a do tego przez łącze bazodanowe (zdarzenie 3);
- **niewłaściwe miejsce na dane z czujników:** 2 mln wierszy dziennie wstawianych pojedynczo do bazy transakcyjnej magazynu powiększa ją i wydłuża backup;
- **pojedyncze punkty awarii:** serwer magazynu bez repliki, backup na tym samym serwerze;
- **aplikacja Access offline** bez mechanizmu synchronizacji i rozstrzygania konfliktów.

**Problemy procesowe i organizacyjne:**
- model odzyskiwania SIMPLE i backup co kilka dni: nikt nie ustalił, ile danych wolno stracić (brak RPO i RTO);
- import cennika zależny od jednej osoby, bez zastępstwa i bez automatyzacji;
- brak monitoringu: awaria agenta replikacji i przekroczenie temperatury nie wywołały alertu;
- brak testów odtwarzania kopii;
- dwuosobowy dział IT przy pięciu technologiach baz; decyzje (NoSQL, Czechy) podejmowane bez analizy wymagań.

**Wniosek:** większość zdarzeń nie wymaga nowej technologii, tylko właściwej konfiguracji istniejącej (transakcje, backup, replikacja z monitoringiem) i rozdzielenia obciążeń.

### Pytanie 12: Rozproszona baza danych i przezroczystość

**Rozproszona baza danych** to zbiór logicznie powiązanych baz, fizycznie rozmieszczonych w kilku węzłach połączonych siecią, zarządzany tak, by użytkownik mógł traktować go jak jedną bazę. Według zasady podstawowej C. J. Date'a dla użytkownika system rozproszony ma wyglądać dokładnie jak scentralizowany. POL-FOOD to baza **heterogeniczna** (różne silniki: SQL Server, Oracle, Access, Excel), a więc trudniejsza niż jednorodna.

**Rodzaje przezroczystości i stan w POL-FOOD:**

| Przezroczystość | Znaczenie | POL-FOOD |
|---|---|---|
| położenia | użytkownik nie musi wiedzieć, w którym węźle są dane | częściowo: procedury centrali ukrywają serwer połączony, ale raporty odwołują się wprost do nazw łączy |
| fragmentacji | zapytanie pisze się do całej tabeli, nie do fragmentów | nie ma: dane aktualne w SPRZEDAZ, stare w ARCHIWUM; raport musi sam połączyć oba |
| replikacji | użytkownik nie wie, że dane mają kopie | tak dla katalogu w magazynie, ale opóźnienie replikacji wyszło na fakturach (zdarzenie 4) |
| transakcji (współbieżności i awarii) | transakcja obejmująca kilka węzłów działa jak lokalna | tak: zatwierdzenie zamówienia w MS DTC (2PC) |
| heterogeniczności | różne silniki widoczne jako jeden system | częściowo: serwery połączone i OPENQUERY ukrywają Oracle, Access i Excel przed aplikacją |

Brak pełnej przezroczystości fragmentacji można uzupełnić **widokiem rozproszonym**, np. widok Zamowienie_Wszystkie jako UNION ALL danych bieżących i archiwalnych; wyzwalacz INSTEAD OF pozwala go nawet modyfikować.

### Pytanie 13: Który typ systemu dla których danych

| Dane | System | Uzasadnienie |
|---|---|---|
| zamówienia, rezerwacje, partie, stany, faktury, płatności, ceny | relacyjna baza (obecne SQL Server i Oracle) | potrzebne transakcje ACID, ograniczenia integralności (FEFO, strefy, statusy), dokładne kwoty |
| katalog produktów, dostawcy, cenniki | relacyjna baza centrali; import z Excela automatyczny | dane słownikowe, współdzielone, z kluczami obcymi |
| odczyty czujników temperatury | baza szeregów czasowych (np. TimescaleDB, InfluxDB) albo osobna tabela partycjonowana po dacie z kompresją, poza bazą transakcyjną; przy dalszym wzroście strumień (Kafka) i magazyn plików kolumnowych (Parquet) | dużo małych zapisów tylko dopisywanych, zapytania po zakresie czasu, agregacje (średnia, maksimum na 5 minut), retencja |
| historia sprzedaży do analiz | hurtownia danych w schemacie gwiazdy (fakt sprzedaży, wymiary: produkt, klient, segment, region, czas) | zapytania analityczne nie obciążają systemu transakcyjnego |
| dane przedstawicieli offline | lokalna baza na urządzeniu (np. SQLite) z synchronizacją do centrali przez replikację scalającą albo baza dokumentowa z synchronizacją offline | praca bez sieci i rozstrzyganie konfliktów |
| skany dokumentów, zdjęcia dostaw, świadectwa HACCP | magazyn plików (obiektów); w bazie tylko metadane i ścieżka | pliki nie powinny obciążać bazy i jej kopii |

Dane z czujników to dla POL-FOOD jeszcze nie Big Data (2 mln małych rekordów na dobę to ok. kilkadziesiąt GB rocznie), więc klaster Hadoop byłby przesadą dla dwuosobowego IT; wystarczy właściwie zaprojektowany magazyn szeregów czasowych.

### Pytanie 21: Transakcja rozproszona i 2PC

**Transakcja rozproszona** obejmuje operacje w kilku niezależnych bazach (zasobach), a mimo to musi zachować ACID: albo zatwierdzą się zmiany we wszystkich bazach, albo w żadnej. Zarządza nią **koordynator** (w SQL Server: MS DTC, Microsoft Distributed Transaction Coordinator), a bazy są **uczestnikami**.

**Protokół dwufazowego zatwierdzania (2PC):**
1. **Faza przygotowania:** koordynator wysyła PREPARE; każdy uczestnik zapisuje zmiany w dzienniku, utrzymuje blokady i odpowiada „gotowy” albo „przerwij”.
2. **Faza zatwierdzenia:** jeśli wszyscy odpowiedzieli „gotowy”, koordynator zapisuje decyzję i wysyła COMMIT; jeśli ktoś odmówił albo nie odpowiedział, wysyła ROLLBACK do wszystkich.

**Zatwierdzenie zamówienia w POL-FOOD:**
```
SET XACT_ABORT ON;
BEGIN DISTRIBUTED TRANSACTION;
  -- Oracle, schemat SPRZEDAZ, przez serwer polaczony
  UPDATE SRV_ORACLE..SPRZEDAZ.ZAMOWIENIE SET STATUS = 'ZATWIERDZONE' WHERE ID = @Id;
  -- magazyn: rezerwacja partii wedlug FEFO
  EXEC SRV_MAGAZYN.HurtowniaMagazyn.dbo.sp_rezerwuj_fefo @Id;
COMMIT TRANSACTION;
```

**Gdy serwer magazynu nie odpowie:**
- przed głosowaniem (faza 1): koordynator po limicie czasu wycofuje całość; zamówienie zostaje „nowe”, nic nie jest zarezerwowane, handlowiec dostaje błąd i może spróbować ponownie;
- po głosowaniu „gotowy”, a przed otrzymaniem decyzji: magazyn jest w stanie **niepewnym (in-doubt)**, trzyma blokady i czeka na koordynatora; po powrocie łączności DTC dokańcza decyzję; w skrajnym przypadku administrator rozstrzyga transakcję ręcznie.

To jest właśnie wada 2PC widoczna w zdarzeniu 3: długie blokady i limity czasu, gdy któryś węzeł jest przeciążony. Dlatego transakcje rozproszone powinny być krótkie i obejmować tylko to, co naprawdę musi być atomowe.

### Pytanie 22: Replikacja migawkowa, transakcyjna i scalająca

| Typ | Działanie | Opóźnienie | Kierunek zmian | Typowe zastosowanie |
|---|---|---|---|---|
| migawkowa (snapshot) | okresowo kopiuje całą publikację (schemat i dane) | do następnej migawki (godziny) | tylko z publikatora | dane zmieniające się rzadko, małe tabele słownikowe, inicjalizacja innych replikacji |
| transakcyjna | początkowa migawka, potem Log Reader Agent czyta zatwierdzone transakcje z dziennika, a Distribution Agent wykonuje je u subskrybenta w tej samej kolejności | sekundy | z publikatora (opcjonalnie subskrybent z natychmiastową aktualizacją przez 2PC) | dane zmieniające się często, potrzebna aktualność i kolejność |
| scalająca (merge) | zmiany wprowadzane u publikatora i subskrybentów, śledzone wyzwalaczami, scalane przy synchronizacji; konflikty rozstrzyga polityka (np. wygrywa publikator, najnowsza zmiana) | do synchronizacji | dwukierunkowo | klienci mobilni i offline |

**Katalog produktów:** replikacja **transakcyjna** (obecne rozwiązanie jest dobre), bo cena musi trafić do magazynu w sekundach, a zmiany wprowadza tylko centrala. Problem ze zdarzenia 4 to nie wybór typu, tylko brak **monitoringu agentów** (alert, gdy opóźnienie przekroczy np. 5 minut, Replication Monitor, tracer tokens) i ręczny import cennika.

**Aplikacja przedstawicieli:** replikacja **scalająca** (albo równoważna synchronizacja offline), bo handlowiec zapisuje zamówienia bez sieci, a po powrocie zmiany muszą płynąć w obie strony. Trzeba zdefiniować rozstrzyganie konfliktów, np. zamówienie zawsze należy do handlowca, a ceny i stany zawsze wygrywają z centrali; rezerwacja partii powinna nastąpić dopiero przy synchronizacji, w transakcji w centrali, a nie w laptopie.

### Pytanie 23: Poziomy izolacji i zdarzenie 1

**Anomalie współbieżności:**
- **brudny odczyt:** transakcja czyta niezatwierdzone zmiany innej, które potem zostają wycofane;
- **utracona modyfikacja:** dwie transakcje czytają tę samą wartość i obie ją zapisują, druga nadpisuje pierwszą;
- **niepowtarzalny odczyt:** ten sam wiersz czytany dwa razy w transakcji daje różne wartości;
- **fantomy:** ponowne zapytanie z tym samym warunkiem zwraca nowe wiersze.

**Poziomy izolacji (SQL Server):**

| Poziom | Brudny odczyt | Niepowtarzalny odczyt | Fantomy |
|---|---|---|---|
| READ UNCOMMITTED | możliwy | możliwy | możliwe |
| READ COMMITTED (domyślny) | nie | możliwy | możliwe |
| REPEATABLE READ | nie | nie | możliwe |
| SERIALIZABLE | nie | nie | nie |
| SNAPSHOT (wersjonowanie wierszy) | nie | nie | nie (ale konflikt zapisu kończy się błędem) |

**Zdarzenie 1** to klasyczny wyścig „sprawdź, potem zapisz” prowadzący do **utraconej modyfikacji**: przy READ COMMITTED obie transakcje odczytały 40 wolnych kartonów, zanim którakolwiek zapisała rezerwację.

**Zapobieganie (od najprostszego):**
- jedna atomowa instrukcja z warunkiem: `UPDATE PARTIA_TOWARU SET Zarezerwowano = Zarezerwowano + @Ilosc WHERE IdPartii = @Id AND Stan - Zarezerwowano >= @Ilosc;` i sprawdzenie @@ROWCOUNT; jeśli 0, zabrakło towaru;
- albo odczyt z blokadą aktualizacji: `SELECT ... FROM PARTIA_TOWARU WITH (UPDLOCK, HOLDLOCK) WHERE ...` wewnątrz transakcji (w Oracle: SELECT ... FOR UPDATE);
- albo poziom SERIALIZABLE dla procedury rezerwacji (kosztem większej liczby blokad i zakleszczeń);
- dodatkowo ograniczenie CHECK (Zarezerwowano <= Stan) jako ostatnia linia obrony: nawet błędny kod nie zapisze ujemnego stanu.

### Pytanie 31: Strategia kopii zapasowych i odtwarzania

**Cele:**

| Dane | RPO | RTO |
|---|---|---|
| zamówienia, rezerwacje, magazyn, finanse | do 15 minut | do 2 godzin |
| katalog i cenniki | 1 dzień (można odtworzyć z plików dostawców) | 4 godziny |
| odczyty czujników | 1 godzina (dane krytyczne dla HACCP, przechowywane rok) | 1 dzień |
| archiwum | 1 tydzień | 1 dzień |

**MS SQL Server (centrala, magazyn):**
- model odzyskiwania **FULL** zamiast SIMPLE (bez tego nie ma kopii dziennika i odtworzenia do punktu w czasie);
- pełna kopia raz w tygodniu (niedziela w nocy), różnicowa codziennie, kopia **dziennika transakcji co 15 minut**;
- WITH CHECKSUM, kompresja i szyfrowanie kopii;
- zadania w **SQL Server Agent** z powiadomieniem operatora przez Database Mail o niepowodzeniu.

**Oracle (sprzedaż, finanse, archiwum):**
- tryb ARCHIVELOG i RMAN: kopia pełna (poziom 0) raz w tygodniu, przyrostowa (poziom 1) codziennie, archiwalne logi redo co 15 minut;
- odtwarzanie do punktu w czasie.

**Przechowywanie (reguła 3-2-1):**
- kopia nigdy tylko na tym samym serwerze; 3 kopie, 2 nośniki (dysk sieciowy NAS i chmura), 1 poza budynkiem;
- kopia w chmurze niemodyfikowalna (immutable), chroni przed ransomware.

**Wysoka dostępność (osobno od backupu):**
- dla magazynu replika gotowa do przejęcia (log shipping albo Always On / mirroring), żeby awaria sprzętu nie oznaczała dwóch dni pracy na wydrukach;
- replika nie zastępuje kopii, bo powieli też błędny DELETE.

**Odtwarzanie po awarii jak w zdarzeniu 2:**
1. kopia końca dziennika (tail-log backup), jeśli plik dziennika przetrwał;
2. odtworzenie pełnej kopii z NORECOVERY;
3. ostatniej różnicowej z NORECOVERY;
4. kolejnych kopii dziennika z NORECOVERY, ostatniej z RECOVERY;
5. sprawdzenie DBCC CHECKDB i spójności z Oracle (zamówienia zatwierdzone przez DTC, a brakujące w magazynie).

**Testy:** raz na kwartał pełne próbne odtworzenie na osobnym serwerze z pomiarem czasu (RTO) i spisaną procedurą, którą wykona każda z dwóch osób IT.

### Pytanie 32: Raport, który zatrzymuje sprzedaż

**Przyczyny:**
- raport analityczny (3 lata, agregacje po kilku wymiarach) działa na bazie transakcyjnej, więc czyta miliony wierszy, zakłada blokady współdzielone i konkuruje o procesor, pamięć i dysk z zatwierdzaniem zamówień;
- dane łączone przez łącze bazodanowe: duża część wierszy przesyłana siecią, a optymalizator ma słabą wiedzę o danych zdalnych;
- prawdopodobnie brak indeksów pod filtry raportu (data, segment, region);
- transakcje rozproszone DTC czekają na zwolnienie blokad i przekraczają limit czasu;
- raport liczy za każdym razem od nowa dane z lat, które się już nie zmieniają.

**Rozwiązania, od najtańszego:**
1. **Inny czas uruchomienia:** raport w nocy z harmonogramu (SQL Server Agent / DBMS_SCHEDULER), wynik do tabeli albo pliku na rano. Koszt prawie zerowy, ale dane z wczoraj.
2. **Indeksy i statystyki:** indeksy na kolumnach filtrów i złączeń, pokrywające kolumny raportu; aktualne statystyki.
3. **Wersjonowanie odczytów:** w SQL Server READ_COMMITTED_SNAPSHOT / SNAPSHOT, w Oracle odczyty są domyślnie wielowersyjne; raport nie blokuje zapisów, ale nadal obciąża serwer.
4. **Prekalkulacja:** widok zmaterializowany w Oracle (odświeżany w nocy) albo tabele agregatów miesięcznych; lata zamknięte liczone raz.
5. **Replika do odczytu:** raporty kierowane na replikę (Oracle Data Guard z otwartym odczytem, SQL Server Always On z repliką do odczytu, albo replikacja transakcyjna do serwera raportowego); baza transakcyjna wolna od raportów.
6. **Hurtownia danych:** proces ETL co noc (albo co godzinę) ładuje fakty sprzedaży do schematu gwiazdy (wymiary: czas, produkt, klient, segment, region), na tym kostka OLAP lub narzędzie BI. Dyrektor dostaje raporty w sekundach, także „wczoraj”.

**Rekomendacja:** od razu kroki 1-3 (dni pracy, niski koszt), potem hurtownia danych (krok 6) w niewielkiej skali, bo spełnia też potrzebę „ile sprzedaliśmy wczoraj” i przyda się po wejściu do Czech.

### Pytanie 33: Dane z czujników temperatury

**Wymagania:**
- ok. 24 odczyty na sekundę (2 mln na dobę);
- alert w ciągu minut przy przekroczeniu progu;
- przechowywanie historii co najmniej rok dla sanepidu, odporne na zmianę;
- raporty HACCP (średnie, maksima, czasy przekroczeń dla każdej strefy).

**Projekt:**
- **Zbieranie:** czujniki wysyłają odczyty do lekkiego brokera komunikatów (MQTT); usługa pośrednicząca zapisuje je **paczkami** (np. co 10 s jeden zapis zbiorczy), a nie jednym INSERT na odczyt.
- **Przechowywanie:** baza szeregów czasowych (np. TimescaleDB na PostgreSQL) albo osobna baza SQL Server z tabelą **partycjonowaną po dniu**, z indeksem grupowanym na (IdCzujnika, Czas) i kompresją kolumnową; poza bazą transakcyjną magazynu, żeby nie wydłużać jej backupu.
- **Agregacja i retencja:** surowe odczyty przez 90 dni, agregaty 1-minutowe (min, max, średnia) przez 3 lata; starsze partycje przenoszone do tańszego magazynu (pliki Parquet), stare usuwane przez przełączenie partycji, bez kosztownego DELETE.
- **Alerty (zdarzenie 5):** reguła strumieniowa: temperatura w mroźni powyżej -18°C przez więcej niż 5 minut, wtedy SMS i e-mail do dyżurnego, a gdy nie potwierdzi w 15 minut, do kierownika. Dodatkowy alert, gdy czujnik nie przysyła danych (awaria czujnika to też ryzyko).
- **Powiązanie z partiami:** przekroczenie temperatury w strefie oznacza automatycznie partie, które w tym czasie leżały w strefie, jako „do oceny jakości” (blokada wydania w procedurze FEFO).
- **Raporty dla sanepidu:** z agregatów, z podpisanym eksportem; surowe dane tylko do odczytu (dopisywanie bez prawa UPDATE i DELETE dla aplikacji).

**Ograniczenia:**
- nowy komponent do utrzymania przy dwuosobowym IT (dlatego wybór możliwie prosty: PostgreSQL z rozszerzeniem albo usługa zarządzana);
- zależność od sieci w magazynie: czujnik lub bramka musi buforować odczyty, gdy brak łączności;
- agregaty tracą szczegóły (krótki skok temperatury), więc progi alertów działają na danych surowych;
- koszt chmury rośnie z retencją; spełnienie wymagań prawnych trzeba potwierdzić z działem jakości.

### Pytanie 41: Ocena pomysłu przeniesienia wszystkiego do MongoDB

**Argumenty za:**
- elastyczny schemat dokumentów (np. różne atrybuty produktów);
- łatwe skalowanie poziome (sharding) i repliki (replica set);
- usługa zarządzana w chmurze zdejmuje z dwuosobowego IT część administracji (backup, aktualizacje);
- możliwy spadek kosztu licencji Oracle.

**Argumenty przeciw:**
- rdzeń POL-FOOD to dane silnie powiązane i transakcyjne: zamówienia, pozycje, partie, rezerwacje, faktury, płatności; wymagają złączeń i transakcji między wieloma dokumentami; MongoDB je obsługuje (od wersji 4.0), ale to nie jest jej mocna strona, a reguły integralności (klucze obce, CHECK) trzeba by przenieść do aplikacji;
- problemy firmy (zdarzenia 1-5) nie wynikają z modelu relacyjnego, tylko z konfiguracji i procesów; po migracji wyścig przy rezerwacji, brak RPO i brak monitoringu zostałyby takie same;
- skala POL-FOOD (kilka tysięcy zamówień dziennie) mieści się w jednym serwerze relacyjnym; skalowanie poziome nie jest potrzebne;
- migracja aplikacji finansowej pisanej pod Oracle, procedur PL/SQL i T-SQL to wielomiesięczny projekt z ryzykiem dla faktur i rozliczeń podatkowych, a zespół nie zna MongoDB.

**Decyzja:** nie przenosić całości do MongoDB. W zamian:
1. naprawić konfigurację (transakcje rezerwacji, backup, monitoring replikacji);
2. uprościć architekturę: w dłuższym okresie sprowadzić dane transakcyjne do jednego silnika relacyjnego (np. przenieść sprzedaż z Oracle do SQL Server albo całość do zarządzanej bazy w chmurze), żeby zniknęły transakcje rozproszone i jedna licencja;
3. tam, gdzie model dokumentowy daje realną korzyść (np. synchronizowana offline aplikacja przedstawicieli, katalog z opisami produktów dla sklepu internetowego), użyć bazy dokumentowej punktowo (polyglot persistence).

Kryteria decyzji: wymagania spójności danych, rzeczywista skala, kompetencje zespołu, koszt i ryzyko migracji, a nie popularność technologii.

### Pytanie 42: Ostrawa - jedna baza czy fragmentacja według kraju

**Wymagania z przypadku:**
- magazyn w Czechach ma działać mimo słabszego łącza;
- katalog towaru ma być wspólny;
- zarząd chce widzieć całość sprzedaży.

**Wariant A: jedna centralna baza w Łodzi.** Proste (jeden schemat, jeden backup), ale każda operacja magazynu w Ostrawie idzie przez internet: opóźnienia, a przy awarii łącza magazyn stoi. Sprzeczne z wymaganiem kierownika magazynu.

**Wariant B (rekomendowany): fragmentacja pozioma i replikacja.**
- **Fragmentacja pozioma** tabel operacyjnych według kraju/magazynu: PARTIA_TOWARU, REZERWACJA, stany i zamówienia czeskich klientów w bazie w Ostrawie (warunek: IdMagazynu = 'CZ'), polskie w Łodzi. Każdy magazyn pracuje lokalnie, także bez łącza.
- **Katalog produktów, dostawcy, kategorie:** jeden właściciel (centrala) i **replikacja transakcyjna** do Ostrawy (tylko do odczytu w Czechach), z polami lokalnymi (nazwa czeska, VAT czeski) jako osobna tabela w węźle CZ (fragmentacja pionowa).
- **Ceny w CZK i inne stawki VAT:** osobny cennik dla rynku; zamrażanie ceny w pozycji zamówienia zostaje bez zmian.
- **Przezroczystość dla raportów:** widok rozproszony łączący fragmenty (UNION ALL) w centrali albo, lepiej, wspólna hurtownia danych zasilana z obu krajów (rozwiązanie z pytania 32).
- **Transfer towaru między magazynami:** transakcja rozproszona (2PC) tylko dla tej rzadkiej operacji albo proces asynchroniczny z kolejką i kompensacją (wydanie w Łodzi, przyjęcie w Ostrawie), żeby awaria łącza nie blokowała obu magazynów.

**Koszty i ryzyka:**
- dodatkowy serwer i licencja (albo baza zarządzana w regionie chmury bliskim Ostrawie);
- więcej administracji: kopie zapasowe obu węzłów, monitoring replikacji, dwa razy więcej miejsc awarii;
- RODO: dane klientów z UE mogą być przetwarzane w obu krajach, ale trzeba to ująć w dokumentacji;
- ryzyko rozjazdu danych przy długiej awarii łącza (rozwiązane przez jasny podział własności danych: każdy fragment ma jednego właściciela).

**Ocena:** wariant B jest droższy w utrzymaniu, ale jako jedyny spełnia wymaganie pracy lokalnej i daje lepsze czasy odpowiedzi. Przy dwóch osobach w IT warto rozważyć zarządzaną usługę w chmurze, żeby koszt administracji nie zjadł korzyści.

### Pytanie 43: Reguły biznesowe w bazie czy w aplikacji

**Reguły w bazie danych:**
- ograniczenia deklaratywne: CHECK (Zarezerwowano <= Stan, temperatura strefy zgodna z wymaganiem produktu przez klucz obcy do słownika stref), UNIQUE, klucze obce, NOT NULL;
- wyzwalacze: blokada przyjęcia mrożonki do strefy suchej, dopuszczalne przejścia statusów zamówienia (nowe, zatwierdzone, zrealizowane, anulowane), dziennik zmian cen;
- procedury składowane: rezerwacja według FEFO (wybór partii o najkrótszej dacie przydatności) i zamrożenie ceny w pozycji zamówienia w tej samej transakcji.

Zalety:
- reguła działa dla każdego źródła zapisu: aplikacji handlowców, importu z Excela, ręcznego poprawiania przez administratora, przyszłej aplikacji czeskiej;
- spójność gwarantowana atomowo w transakcji, bez wyścigów (zdarzenie 1);
- jedno miejsce prawdy, łatwy audyt dla HACCP.

Wady:
- logika trudniejsza do testowania i wersjonowania;
- zależność od dialektu (T-SQL i PL/SQL), co utrudnia migrację;
- wyzwalacze ukrywają działanie i obciążają zapisy;
- trudniej o czytelne komunikaty błędów dla użytkownika.

**Reguły w aplikacji:**

Zalety:
- czytelny kod w jednym języku, testy jednostkowe;
- bogatsza logika (np. podpowiedź zamiennika produktu);
- dobre komunikaty dla użytkownika;
- niezależność od bazy.

Wady:
- każda aplikacja i każdy import musi powtórzyć regułę, a jedna pominięta ścieżka psuje dane;
- przy współbieżności wraca problem „sprawdź, potem zapisz”;
- bezpośredni zapis do bazy omija reguły.

**Proponowany podział:**
- **w bazie** to, co chroni poprawność danych i musi obowiązywać zawsze: klucze, CHECK, zgodność strefy, niemożność rezerwacji ponad stan, dopuszczalne przejścia statusów, zamrożenie ceny i rezerwacja FEFO w procedurze transakcyjnej (aplikacja ma prawo tylko do wywołania procedury, nie do bezpośredniego zapisu tabel);
- **w aplikacji** to, co dotyczy wygody i procesu: walidacja formularza przed wysłaniem (szybka informacja dla użytkownika, ale nie jedyna kontrola), podpowiedzi, kolejność ekranów, reguły handlowe zmieniające się często (rabaty, promocje), które łatwiej wdrażać w kodzie aplikacji.

**Ocena:** dla POL-FOOD, gdzie dane zapisuje kilka systemów i źródeł (Access, Excel, dwie bazy, wkrótce Czechy), a błąd oznacza zepsuty towar lub kontrolę sanepidu, reguły bezpieczeństwa żywności i stanów powinny być w bazie. Aplikacja je powtarza tylko dla wygody użytkownika.
