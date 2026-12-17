# Instagram - odpowiedzi w skrócie

> Krótka wersja odpowiedzi z pliku 06_Instagram_odpowiedzi_wzorcowe, do studium przypadku 05_Instagram_studium_przypadku.

## Pytania podstawowe

### Pytanie 11: Na czym polega normalizacja i kiedy warto od niej świadomie odstąpić?

Normalizacja to taki podział danych na tabele, żeby każdy fakt był zapisany w jednym miejscu. Wtedy dane nie mogą być ze sobą sprzeczne.

- **1NF:** w polu jest jedna wartość, więc każdy hashtag ma własny wiersz.
- **2NF:** kolumny zależą od całego klucza, więc post i jego hashtagi to osobne tabele.
- **3NF:** kolumny zależą tylko od klucza, więc e-mail autora trafia do tabeli użytkowników.

Odstępuję od niej, gdy wartość czyta się znacznie częściej, niż zmienia, i da się ją odtworzyć. Przykładem jest licznik polubień, zmieniany w tej samej transakcji co lista polubień.

### Pytanie 12: Jaką rolę pełni pamięć podręczna i jakie niesie ryzyko?

Trzyma w RAM-ie kopie często czytanych wyników, żeby nie pytać bazy wielokrotnie o to samo. Może w niej być tylko to, co da się odtworzyć z bazy: liczba polubień tak, ale nowy komentarz dopiero po zapisie w bazie.

Ryzyka są trzy. Kopia może być nieaktualna, więc usuwam ją przy zmianie i nadaję jej czas ważności. Wiele serwerów może naraz pytać o brakujący wpis, więc odświeża go tylko jeden. Po awarii pamięci cały ruch trafia do bazy, więc potrzebnych jest kilka serwerów pamięci.

## Pytania sprawdzające

### Pytanie 21: Jak widoki, procedury składowane i uprawnienia pomagają chronić treści z kont prywatnych?

Błąd wziął się stąd, że każda aplikacja sprawdzała regułę sama. Trzeba zapisać ją raz, w bazie.

- **Widok** pokazuje tylko posty z kont publicznych.
- **Procedura** dostaje widza i autora, i zwraca posty, gdy konto jest publiczne, widz jest autorem albo autor go zaakceptował.
- **Uprawnienia** odbierają aplikacji bezpośredni dostęp do tabeli, więc reguły nie da się ominąć.

Baza nie chroni samych plików. Zdjęcia z kont prywatnych potrzebują podpisanych adresów, ważnych krótko.

### Pytanie 22: Czym jest zakleszczenie i jak mu zapobiec przy wzajemnym obserwowaniu?

To sytuacja, w której dwie transakcje czekają na siebie nawzajem. Anna obserwuje Bartka i blokuje swój wiersz, a Bartek w tej samej chwili blokuje swój. Każde potrzebuje teraz wiersza drugiej osoby. Baza przerywa jedną transakcję i stąd błąd.

Rozwiązaniem jest stała kolejność: obie transakcje zmieniają najpierw wiersz z mniejszym identyfikatorem. Dodatkowo aplikacja ponawia przerwaną operację. Niższy poziom izolacji nie pomoże, bo zapisy i tak blokują wiersze.

## Pytania analityczne

### Pytanie 31: Jak przechowywać i usuwać treści, które wygasają po 24 godzinach?

Rozdzielam dwie rzeczy: treść musi zniknąć z ekranu dokładnie po 24 godzinach, ale z dysku może zniknąć później. Zapytanie pomija więc wygasłe wpisy, a sprzątanie działa osobno.

Docelowo wybieram Cassandrę, bo sama usuwa wpisy po ustawionym czasie, a Stories nie potrzebują złączeń. Doraźnie wystarczy usuwanie małymi porcjami zamiast jednego dużego polecenia. Trzeba też pamiętać o usunięciu plików i o zachowaniu treści zgłoszonych do moderacji.

### Pytanie 32: Jak ustalić, czy spadek liczby polubień to zmiana zachowania, czy błąd?

1. Porównuję raport z bazą. Jeśli w bazie spadku nie ma, błąd jest w raporcie.
2. Porównuję dzień z tym samym dniem w poprzednich tygodniach.
3. Dzielę wynik według wersji aplikacji, systemu i godziny. Spadek tylko w nowej wersji wskazuje na jej błąd, a spadek wszędzie od jednej godziny na awarię.
4. Porównuję te same osoby przed aktualizacją i po niej, bo zbieżność w czasie nie jest dowodem.

Jeśli ślad prowadzi do nowej wersji, od razu wstrzymuję jej udostępnianie, a potem szukam błędu.

## Pytania oceniające

### Pytanie 41: Rekomendacje na podstawie podobnych użytkowników czy cech treści?

Metoda oparta na podobnych użytkownikach dobrze odkrywa nowe zainteresowania, ale nie radzi sobie bez historii. Metoda oparta na cechach treści radzi sobie z nowym postem, ale poleca ciągle to samo.

Wybieram połączenie obu, bo jedna nadrabia słabości drugiej. Nowy użytkownik wskazuje kilka tematów i dostaje posty według treści, a z czasem coraz więcej poleceń pochodzi od podobnych osób. Skuteczność sprawdzam testem A/B: czy ludzie wracają do zakładki Explore, a nie tylko, ile czasu w niej spędzają.

### Pytanie 42: Jak zrealizować żądanie usunięcia konta?

Usunięcie danych jest najuczciwsze, ale nieodwracalne. Samo oznaczenie łatwo cofnąć, ale dane nadal istnieją. Anonimizacja nadaje się tylko do statystyk.

Wybieram wszystkie trzy po kolei. Konto od razu znika z aplikacji, po krótkim okresie, na przykład 30 dniach, dane są trwale usuwane, a do analiz zostają same zestawienia zbiorcze. Każdy system potwierdza usunięcie swojej części. Po odtworzeniu kopii zapasowej usunięcie trzeba powtórzyć.
