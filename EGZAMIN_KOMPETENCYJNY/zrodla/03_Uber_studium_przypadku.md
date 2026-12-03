# Studium przypadku: Uber - aplikacja do zamawiania przejazdów

| Pole | Wartość |
|---|---|
| Autor | Mateusz Mróz (251190) |
| Kierunek / specjalność | Informatyka / Eksploracja, analiza i bazy danych |
| Poziom studiów | studia I stopnia |
| Czas | 120 min na przygotowanie, 10-15 min rozmowy z komisją |

> Opis działania aplikacji jest ogólnie znany. Architekturę i liczby uproszczono i przyjęto na potrzeby zadania; nie opisują one dokładnie systemu firmy Uber.

## Opis przypadku

### Czym jest Uber

Uber to aplikacja, w której pasażer zamawia przejazd, a najbliższy wolny kierowca go przyjmuje. Pasażer widzi cenę przed zamówieniem, śledzi samochód na mapie i płaci kartą w aplikacji. Po kursie pasażer i kierowca wystawiają sobie oceny. Firma działa w wielu krajach, a w godzinach szczytu ceny rosną (tzw. dynamiczne ceny), gdy chętnych jest więcej niż kierowców.

### Jak działa system (założenia do zadania)

- **Aplikacje:** osobna dla pasażera i dla kierowcy, na telefony z Androidem i iOS.
- **Konta, przejazdy i płatności:** relacyjna baza danych. Każdy przejazd ma status: zamówiony, przyjęty, w trakcie, zakończony, anulowany. Płatność jest pobierana po zakończeniu kursu.
- **Położenie kierowców:** aplikacja kierowcy wysyła pozycję GPS co 4 sekundy. Przy 500 tysiącach kierowców aktywnych jednocześnie to około 125 tysięcy zapisów na sekundę. Pozycje trafiają do szybkiej bazy NoSQL typu klucz-wartość, bo liczy się tylko ostatnie położenie.
- **Historia zdarzeń:** wszystkie zdarzenia (pozycje, zamówienia, anulowania, ceny) płyną przez Apache Kafka do klastra Hadoop. Tam co noc liczone są raporty, a zespół analityków w Apache Spark bada, gdzie i kiedy brakuje kierowców.
- **Dopasowanie kierowcy:** system szuka wolnych kierowców w promieniu kilku kilometrów od pasażera i wysyła zlecenie najbliższemu.

### Problemy zgłaszane przez użytkowników i zespół

1. **Podwójne przyjęcie kursu.** Zdarza się, że dwóch kierowców w tej samej chwili kliknie „Przyjmij” i obaj jadą do tego samego pasażera.
2. **Pobrana opłata, brak kursu.** Po awarii serwera płatności część pasażerów została obciążona za przejazd, który w systemie miał status „anulowany”.
3. **Wolne wyszukiwanie kierowców.** W dużych miastach w piątek wieczorem dopasowanie trwa kilkanaście sekund, a pasażerowie rezygnują.
4. **Raporty obciążają bazę.** Dział finansów uruchamia raporty miesięczne bezpośrednio na bazie przejazdów, co spowalnia zamawianie kursów.
5. **Awaria centrum danych.** Po awarii zasilania w jednym regionie przez 40 minut nie dało się zamówić przejazdu, a część danych z ostatnich minut przed awarią zaginęła.

## Pytania

### Pytania podstawowe

- **Pytanie 11:** Jakie dane przechowuje aplikacja Uber? Podziel je na grupy i wskaż, które pasują do bazy relacyjnej, a które do bazy NoSQL.
- **Pytanie 12:** Wyjaśnij, czym jest klucz główny i klucz obcy. Podaj przykład tabel dla przejazdów w Uberze.
- **Pytanie 13:** Do czego w Uberze służą Kafka, Hadoop i Spark?

### Pytania sprawdzające

- **Pytanie 21:** Czym jest transakcja i właściwości ACID? Jak transakcja chroni przed problemem 2 (pobrana opłata, brak kursu)?
- **Pytanie 22:** Czym jest indeks w bazie danych? Jak indeks może przyspieszyć wyszukiwanie kierowców (problem 3)?
- **Pytanie 23:** Czym jest replikacja danych i do czego się jej używa?

### Pytania analityczne

- **Pytanie 31:** Skąd bierze się podwójne przyjęcie kursu (problem 1)? Zaproponuj rozwiązanie w bazie danych.
- **Pytanie 32:** Zaproponuj rozwiązanie problemu 4 (raporty obciążają bazę).
- **Pytanie 33:** Zaproponuj strategię kopii zapasowych i odporności na awarię (problem 5).

### Pytania oceniające - do wyboru jedno

- **Pytanie 41:** Czy Uber mógłby trzymać wszystkie dane w jednej bazie relacyjnej? Oceń taki pomysł.
- **Pytanie 42:** Oceń, czy dynamiczne ceny lepiej liczyć w bazie relacyjnej, czy w systemie przetwarzania strumieniowego (Kafka, Spark).
- **Pytanie 43:** Jakie dane osobowe przetwarza Uber i jak je zabezpieczyć w bazie danych? Oceń zagrożenia.
