# Instagram - odpowiedzi wzorcowe

> Odpowiedzi do studium przypadku z pliku 05_Instagram_studium_przypadku. Na egzaminie wybiera się jedno pytanie oceniające; tu są opracowane oba.

## Pytania podstawowe

### Pytanie 11: Na czym polega normalizacja i kiedy warto od niej świadomie odstąpić?

Normalizacja to taki podział danych na tabele, żeby każdy fakt był zapisany w jednym miejscu. Jej celem nie jest oszczędność dysku, tylko poprawność: jeśli fakt ma jedną kopię, nie może być sprzeczny sam ze sobą.

W problemie 1 jeden wiersz zawiera post, dane autora i listę hashtagów. Skutki są trzy. Zmiana e-maila wymaga poprawienia wszystkich postów autora. Nie da się zapisać użytkownika, który nic jeszcze nie opublikował. Usunięcie ostatniego posta usuwa też dane autora.

| Postać | Warunek | Co zmieniam w tej tabeli |
|---|---|---|
| 1NF | w polu jest jedna wartość | każdy hashtag dostaje własny wiersz, a kluczem jest para (IdPostu, Hashtag) |
| 2NF | kolumny zależą od całego klucza | opis i autor zależą tylko od posta, więc powstają tabele Post i PostHashtag |
| 3NF | kolumny nie zależą od innych kolumn spoza klucza | nazwa i e-mail zależą od autora, więc trafiają do tabeli Uzytkownik |

Teraz e-mail jest zapisany raz i poprawia się go w jednym wierszu.

**Kiedy odstąpić.** Liczbę polubień można policzyć z tabeli Polubienie, więc kolumna z gotowym licznikiem to powtórzenie. Mimo to warto ją mieć, bo bez niej każde wyświetlenie posta liczyłoby wiersze od nowa. Takie odstępstwo, czyli denormalizacja, jest uzasadnione, gdy spełnia trzy warunki:

- wartość czyta się znacznie częściej, niż zmienia;
- można ją odtworzyć z danych źródłowych;
- zmienia się w tej samej transakcji co dane źródłowe.

E-mail autora skopiowany do posta nie przechodzi już pierwszego z nich: przy postach prawie nikt go nie czyta. Dlatego zaczynam od postaci znormalizowanej, a kopię dodaję dopiero wtedy, gdy pomiar pokaże, że jest potrzebna.

### Pytanie 12: Jaką rolę pełni pamięć podręczna i jakie niesie ryzyko?

Baza danych odpowiada za to, żeby dane były prawdziwe i trwałe. Pamięć podręczna odpowiada za to, żeby nie pytać bazy wielokrotnie o to samo. Trzyma w pamięci RAM kopie wyników, które są często potrzebne.

Serwer najpierw szuka danych w pamięci podręcznej. Gdy ich nie znajdzie, pyta bazę i zapisuje wynik w pamięci. Przy zmianie danych zapisuje nową wartość w bazie, a starą kopię usuwa. Jeśli popularny post jest czytany tysiąc razy między zmianami, do bazy może trafić jedno zapytanie zamiast tysiąca.

**Wniosek, który porządkuje projekt:** w pamięci podręcznej może być tylko to, co da się odtworzyć z bazy.

| Dane | Pamięć podręczna | Uzasadnienie |
|---|---|---|
| liczba polubień, treść posta | tak | częsty odczyt, chwilowe opóźnienie nikomu nie szkodzi |
| profil użytkownika | tak | rzadko się zmienia |
| nowy komentarz | dopiero po zapisie w bazie | awaria pamięci nie może go skasować |
| uprawnienia do konta prywatnego | ostrożnie, na krótko | stara kopia pokazałaby post osobie, której dostęp odebrano |

**Ryzyka i odpowiedź na nie:**

- **Nieaktualna kopia.** Usuwam ją przy każdej zmianie, a dodatkowo nadaję jej czas ważności. Nawet jeśli usunięcie się nie powiedzie, błąd sam zniknie po chwili.
- **Jednoczesny brak kopii.** Gdy wygasa wpis popularnego posta, wiele serwerów naraz pyta bazę. Pozwalam odświeżyć go jednemu, a pozostałe przez chwilę dostają starą wartość.
- **Awaria pamięci podręcznej.** Cały ruch trafia wtedy do bazy. Potrzebnych jest kilka serwerów pamięci i ograniczenie liczby zapytań, żeby awaria pomocniczego elementu nie zatrzymała głównego.

Pamięć podręczna zmniejsza więc obciążenie, ale dokłada drugą kopię danych, której trzeba pilnować. Najpierw sprawdzam, czy problemu nie rozwiąże lepszy indeks.

## Pytania sprawdzające

### Pytanie 21: Jak widoki, procedury składowane i uprawnienia pomagają chronić treści z kont prywatnych?

Przyczyną problemu 3 nie jest jeden pominięty warunek, tylko to, że reguła istnieje w kilku kopiach. Każda nowa aplikacja to kolejna okazja, żeby o niej zapomnieć. Regułę trzeba zapisać raz, w miejscu, którego nie da się ominąć.

- **Widok** to zapisane zapytanie, z którego korzysta się jak z tabeli. Widok PostPubliczny pokazuje tylko posty z kont publicznych. Wystarczy tam, gdzie nie ma zalogowanej osoby, na przykład na stronie dostępnej z wyszukiwarki.
- **Procedura składowana** to kod zapisany w bazie, który przyjmuje parametry. Procedura PokazPosty dostaje identyfikator widza i autora, więc może sprawdzić, co łączy te dwie osoby.
- **Uprawnienia** zamykają obejście. Aplikacja może uruchomić procedurę i czytać widok, ale nie może czytać tabeli Post.

Procedura zwraca posty, gdy spełniony jest jeden z trzech warunków:

```sql
WHERE p.IdAutora = @IdAutora
  AND (u.CzyPrywatne = 0
       OR p.IdAutora = @IdWidza
       OR EXISTS (SELECT 1 FROM Obserwacja o
                  WHERE o.IdObserwujacego = @IdWidza
                    AND o.IdObserwowanego = @IdAutora
                    AND o.Status = 'zaakceptowana'))
```

Dopiero połączenie tych elementów rozwiązuje problem. Sama procedura nic nie da, jeśli programista nadal może odczytać tabelę bezpośrednio.

**Czego baza nie załatwi:**

- Procedura ufa identyfikatorowi widza. Serwer musi go brać z sesji zalogowanego użytkownika, a nie z danych przysłanych przez telefon.
- Baza chroni adres zdjęcia, a nie plik. Kto zna adres, mógłby otworzyć zdjęcie bezpośrednio. Pliki z kont prywatnych powinny mieć adresy podpisane i ważne krótko.

Wadą jest przeniesienie części logiki do bazy, gdzie trudniej ją testować i wersjonować. Przy regule prywatności ten koszt przyjmuję, bo skutkiem błędu jest ujawnienie cudzych danych.

### Pytanie 22: Czym jest zakleszczenie i jak mu zapobiec przy wzajemnym obserwowaniu?

Zakleszczenie to sytuacja, w której dwie transakcje czekają na siebie nawzajem. Każda trzyma blokadę potrzebną drugiej, więc żadna nie może skończyć. Zwykłe czekanie kiedyś minie, a zakleszczenie nie minie nigdy.

Obserwowanie zmienia dwa liczniki: liczbę obserwowanych u jednej osoby i liczbę obserwujących u drugiej.

| Krok | Anna obserwuje Bartka | Bartek obserwuje Annę |
|---|---|---|
| 1 | zmienia i blokuje wiersz Anny | zmienia i blokuje wiersz Bartka |
| 2 | chce zmienić wiersz Bartka, czeka | chce zmienić wiersz Anny, czeka |

Baza wykrywa takie koło, przerywa jedną transakcję i wycofuje jej zmiany. Dane pozostają poprawne, ale jedna osoba widzi błąd. To wyjaśnia, dlaczego problem 4 pojawia się tylko czasem: obie operacje muszą się nałożyć w ułamku sekundy.

**Rozwiązanie: stała kolejność.** Obie transakcje zmieniają najpierw wiersz z mniejszym identyfikatorem, a potem z większym. Druga transakcja zatrzyma się wtedy już na pierwszym kroku, nie trzymając niczego, na co czeka pierwsza. Koło nie może powstać.

**Uzupełnienie:**

- Aplikacja ponawia przerwaną transakcję po krótkiej, losowej przerwie. Inne operacje też mogą się zakleszczyć, więc to zabezpieczenie jest potrzebne zawsze.
- Transakcja jest krótka. Wysłanie powiadomienia odbywa się po jej zatwierdzeniu, a nie w środku.

**Czego bym nie zrobił.** Obniżenie poziomu izolacji nie pomoże, bo zapisy blokują wiersze na każdym poziomie. Blokowanie całej tabeli usunęłoby zakleszczenie, ale kazałoby wszystkim użytkownikom czekać w jednej kolejce.

Stała kolejność usuwa przyczynę, a ponowienie łagodzi skutek. Potrzebne są oba, ale zaczynam od przyczyny.

## Pytania analityczne

### Pytanie 31: Jak przechowywać i usuwać treści, które wygasają po 24 godzinach?

W problemie 5 połączono dwie różne rzeczy: moment, w którym treść przestaje być widoczna, i moment, w którym znika z dysku. Tylko pierwszy musi nastąpić dokładnie po 24 godzinach. Drugi może poczekać na dogodną porę.

**Krok 1: widoczność.** Każda treść ma zapisany czas wygaśnięcia, a zapytanie pobiera tylko te, które jeszcze nie wygasły. Użytkownik zawsze widzi poprawny stan, nawet jeśli sprzątanie się opóźni.

**Krok 2: usuwanie.** Jedno duże polecenie jest kosztowne, bo blokuje wiele wierszy, a każdy usunięty wiersz trafia do dziennika transakcji.

| Sposób | Zaleta | Ograniczenie |
|---|---|---|
| usuwanie małymi porcjami | najprostsza zmiana, krótkie blokady | tyle samo pracy, tylko rozłożonej w czasie |
| partycje, czyli podział tabeli na odcinki czasu | cały odcinek usuwa się niemal od razu | trzeba stale tworzyć nowe partycje |
| baza z czasem życia wpisów (TTL), np. Cassandra | baza sama pomija i usuwa wygasłe wpisy | brak złączeń i kluczy obcych |

**Wybór.** Docelowo proponuję Cassandrę. Stories zapisuje się bardzo często, a czyta zawsze tak samo: aktualne treści wskazanego autora. Złączenia nie są tu potrzebne, a system już z tej bazy korzysta. Doraźnie wprowadziłbym usuwanie małymi porcjami, bo można to zrobić od razu, bez zmiany bazy.

**O czym łatwo zapomnieć:**

- **Pliki.** Usunięcie wpisu nie usuwa zdjęcia ani filmu. Magazyn plików potrzebuje własnej reguły wygasania, ustawionej nieco później niż 24 godziny, żeby widoczny wpis nigdy nie wskazywał brakującego pliku.
- **Zgłoszenia.** Treść zgłoszona jako naruszenie zasad nie może zniknąć przed oceną moderatora. Przy zgłoszeniu trzeba ją skopiować w osobne miejsce.
- **Statystyki.** Liczbę wyświetleń zapisuję oddzielnie, jeśli autor ma ją widzieć po wygaśnięciu.

### Pytanie 32: Jak ustalić, czy spadek liczby polubień to zmiana zachowania, czy błąd?

Raport nie pokazuje zachowania ludzi, tylko zapis tego zachowania. Między dotknięciem ekranu a wykresem jest aplikacja, serwer, baza i proces liczący raport. Każdy z tych elementów mógł zawieść, więc zaczynam od sprawdzenia danych, a dopiero potem szukam przyczyn po stronie ludzi.

**1. Czy spadek jest prawdziwy?** Porównuję raport z liczbą wierszy w tabeli Polubienie. Jeśli w bazie spadku nie ma, błąd leży w raporcie, na przykład nie wczytała się część danych. Sprawdzam też, czy doba w raporcie jest pełna i liczona w tej samej strefie czasowej.

**2. Czy jest nietypowy?** Porównuję dzień z tym samym dniem tygodnia w poprzednich tygodniach. Różnica między niedzielą a poniedziałkiem może być zupełnie normalna.

**3. Kogo dotyczy?** Dzielę wynik według systemu, wersji aplikacji, regionu i godziny. To najważniejszy krok, bo każda przyczyna zostawia inny ślad:

| Co widać | Prawdopodobna przyczyna |
|---|---|
| spadek tylko w nowej wersji na Androida | błąd w tej wersji |
| spadek we wszystkich wersjach od jednej godziny | awaria serwera lub procesu zbierania danych |
| tyle samo polubień na osobę, ale mniej aktywnych osób | święto, wydarzenie albo problem z logowaniem |
| mniej polubień na osobę we wszystkich grupach | zmiana zachowania albo zmiana kolejności postów |

**4. Czy to na pewno ta przyczyna?** Nowa wersja pojawiła się dzień wcześniej, ale zbieżność w czasie nie jest dowodem. Porównuję te same osoby przed aktualizacją i po niej, a obok osoby, które jeszcze nie zaktualizowały aplikacji. Jeśli spadek widać tylko w pierwszej grupie, podejrzenie jest mocne. Potwierdza je odtworzenie błędu na telefonie.

**Decyzja.** Jeśli ślad prowadzi do nowej wersji, wstrzymuję jej udostępnianie jeszcze przed znalezieniem błędu w kodzie. Wstrzymanie mało kosztuje, a każda kolejna godzina powiększa szkodę. Okres z błędem oznaczam w danych, żeby nie uczyły się na nim modele rekomendacji. Na przyszłość ustawiam alert na liczbę polubień na aktywną osobę, osobno dla każdej wersji.

## Pytania oceniające

### Pytanie 41: Rekomendacje na podstawie podobnych użytkowników czy cech treści?

**Podobni użytkownicy (collaborative filtering).** System nie musi wiedzieć, co jest na zdjęciu. Jeśli dwie osoby lubiły dotąd te same posty, to post polubiony przez jedną może spodobać się drugiej.

**Cechy treści (content-based filtering).** System opisuje post: temat, hashtagi, obraz, dźwięk. Poleca posty podobne do tych, które użytkownik już polubił.

| Kryterium | Podobni użytkownicy | Cechy treści |
|---|---|---|
| Nowy post | słabo, nikt go jeszcze nie ocenił | dobrze, cechy są znane od razu |
| Nowy użytkownik | słabo, brak historii | słabo, ale wystarczy kilka wybranych tematów |
| Odkrywanie nowych zainteresowań | dobre | ograniczone, poleca to samo |
| Wyjaśnienie polecenia | trudne | łatwe: „bo lubisz fotografię górską” |
| Główne ryzyko | wzmacnianie tego, co już popularne | zamknięcie w jednym temacie |

**Ocena.** Wady obu metod są różne, więc można je wzajemnie uzupełnić. Pierwsza potrzebuje historii, a na Instagramie stale przybywa nowych postów i osób, które jej nie mają. Druga radzi sobie z nowym postem, ale rzadko czymś zaskoczy.

**Wybór: rozwiązanie mieszane.** Obie metody wskazują po kilkaset kandydatów, a osobny model ustala ich kolejność. Nowy użytkownik wybiera na początku kilka tematów i dostaje rekomendacje według treści. Z każdą reakcją rośnie udział metody opartej na podobnych osobach. Niewielką część miejsc zostawiam na treści spoza dotychczasowych zainteresowań, żeby system mógł się czegoś o użytkowniku dowiedzieć. To odpowiada wprost na problem 7.

**Jak sprawdzę, że działa.** Najpierw na danych historycznych: czy model wskazałby posty, które użytkownik później polubił. Potem w teście A/B, w którym losowa część osób dostaje nową wersję. Mierzę, czy wracają do zakładki Explore po tygodniu i po miesiącu. Samego czasu w aplikacji nie wybrałbym na główną miarę, bo rośnie też wtedy, gdy ktoś długo szuka i nic nie znajduje. Dodatkowo śledzę liczbę ukrytych i zgłoszonych postów.

**Kiedy wybrałbym inaczej.** W małym serwisie, bez dużej historii zachowań, zacząłbym od samych cech treści i listy najpopularniejszych postów.

### Pytanie 42: Jak zrealizować żądanie usunięcia konta?

Trzeba pogodzić trzy interesy. Użytkownik ma prawo do usunięcia swoich danych. Może też zmienić zdanie albo paść ofiarą włamania. Firma chce zachować poprawne statystyki, do których nie potrzebuje wiedzieć, kim był.

| Sposób | Zaleta | Wada |
|---|---|---|
| Usunięcie danych | najpełniej realizuje prawo użytkownika | nieodwracalne, także po pomyłce lub włamaniu |
| Oznaczenie jako usunięte | łatwe cofnięcie, spójne powiązania | dane nadal istnieją, a każde zapytanie musi je pomijać |
| Anonimizacja | statystyki pozostają poprawne | trudna, bo osobę można czasem rozpoznać po zestawie szczegółów |

**Ocena.** Samo oznaczenie nie wystarcza, bo z punktu widzenia użytkownika niczego nie usunięto. Natychmiastowe usunięcie jest uczciwe, ale nie chroni przed pomyłką. Anonimizacja nadaje się do statystyk, a nie do zdjęć i wiadomości, które same w sobie wskazują osobę.

**Wybór: trzy sposoby użyte po kolei.**

1. **Od razu:** konto zostaje oznaczone i znika z aplikacji. Właściciel może je przywrócić.
2. **Po krótkim, jawnie podanym okresie, na przykład 30 dniach:** profil, zdjęcia, komentarze i polubienia zostają trwale usunięte. RODO każe działać bez zbędnej zwłoki, więc ten okres musi być krótki i uzasadniony.
3. **W danych do analiz:** pozostają tylko zestawienia zbiorcze, na przykład liczba polubień w kraju w danym dniu. Zamiana nazwy użytkownika na numer to jeszcze nie anonimizacja, bo historia działań nadal opisuje jedną osobę.

**Wykonanie jest trudniejsze niż decyzja.** Dane są w kilku systemach, a jedna transakcja ich nie obejmie. Żądanie trafia więc do kolejki, a każdy system usuwa swoją część i potwierdza wykonanie. Nieudany krok jest powtarzany, dlatego ponowne usunięcie nie może powodować błędu. Dopiero komplet potwierdzeń zamyka sprawę.

Osobno trzeba potraktować kopie zapasowe. Nie usuwa się z nich pojedynczych osób, tylko ustala krótki czas przechowywania całej kopii. Firma zapisuje też listę zrealizowanych żądań, samych identyfikatorów, żeby po odtworzeniu kopii usunąć te konta ponownie.

**Kiedy wybrałbym inaczej.** Danych, które prawo każe przechowywać, na przykład rozliczeń z reklamodawcami, nie usuwam razem z kontem. Przenoszę je do osobnego miejsca z ograniczonym dostępem i usuwam po upływie wymaganego terminu.
