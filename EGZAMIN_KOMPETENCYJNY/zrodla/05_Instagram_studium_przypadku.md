# Studium przypadku: Instagram - aplikacja do dzielenia się zdjęciami

| Pole | Wartość |
|---|---|
| Kierunek / specjalność | Informatyka / Eksploracja, analiza i bazy danych |
| Poziom studiów | studia I stopnia |
| Czas | 120 min na przygotowanie, potem rozmowa z komisją |
| Liczba odpowiedzi | 7: po dwie na poziomie podstawowym, sprawdzającym i analitycznym oraz jedna oceniająca, do wyboru z dwóch |

> Historia i liczby pochodzą z publicznych źródeł, oznaczonych numerami w nawiasach i wypisanych na końcu. Miejsca oznaczone słowem „założenie” dodano na potrzeby zadania. Firma Meta nie opisuje publicznie całego dzisiejszego systemu, więc architektura jest uproszczona.

## Opis przypadku

### Historia

W 2009 roku Kevin Systrom zaczął pisać aplikację Burbn. Użytkownik meldował się w niej w odwiedzanych miejscach i dodawał zdjęcia. Wkrótce dołączył Mike Krieger. Obaj uznali, że Burbn za bardzo przypomina działający już serwis Foursquare, więc zostawili z niego to, co ludzie lubili najbardziej: zdjęcia [1].

Tak powstał Instagram. Pojawił się 6 października 2010 roku, tylko na iPhone'a. Pierwszego dnia zarejestrowało się ponad 25 tysięcy osób, a w grudniu było ich już milion [1][2].

| Rok | Co się stało | Skala |
|---|---|---|
| 2010 | start aplikacji | 1 mln użytkowników w grudniu |
| 2011 | system utrzymuje 3 inżynierów | 14 mln użytkowników, 150 mln zdjęć |
| 2012 | wersja na Androida; Facebook kupuje firmę za około 1 mld dolarów | 30 mln użytkowników |
| 2013 | filmy i wiadomości prywatne; początek przenosin z chmury Amazona do centrów danych Facebooka | 200 mln użytkowników, 20 mld zdjęć |
| 2015 | praca w trzech centrach danych zamiast w jednym | 400 mln użytkowników, ponad milion żądań na sekundę |
| 2016 | Stories; kolejność postów ustala algorytm, a nie czas | |
| 2018 | | ponad 1 mld użytkowników |
| 2020 | Reels, czyli krótkie filmy | |
| 2025 | | 3 mld użytkowników miesięcznie |

Źródła tabeli: [1][2][3][5][8].

### Co robi użytkownik

Użytkownik zakłada konto, obserwuje innych i dodaje posty ze zdjęciem lub filmem, opisem i hashtagami. Po otwarciu aplikacji widzi **feed**, czyli listę postów od obserwowanych osób i postów poleconych. Może polubić post, skomentować go i napisać wiadomość. W zakładce Explore dostaje treści od osób, których jeszcze nie obserwuje.

Obserwowanie działa w jedną stronę. Dlatego zwykłe konto ma kilkuset obserwujących, a konto gwiazdy ponad sto milionów. Ta różnica jest źródłem wielu problemów technicznych.

### Jak działa system

![Uproszczona architektura Instagrama](img/instagram_architektura.svg)

- **Serwery aplikacji** są napisane w Pythonie, we frameworku Django. Nie przechowują danych, więc łatwo dołożyć kolejne [3][5].
- **PostgreSQL** to relacyjna baza danych. Trzyma użytkowników, opisy zdjęć, komentarze i polubienia [3][4][5].
- **Cassandra** to rozproszona baza NoSQL. Instagram używa jej od 2012 roku, między innymi do feedu, skrzynki wiadomości i wykrywania oszustw. Zastąpiła tam bazę Redis, która musiała mieścić wszystkie dane w pamięci RAM [6].
- **Memcached** to pamięć podręczna (cache). Trzyma w RAM-ie wyniki, o które serwery pytają najczęściej, na przykład liczbę polubień [5].
- **Magazyn plików i CDN.** Zdjęcia i filmy nie leżą w bazie danych. Leżą w magazynie plików (na początku Amazon S3), a do telefonu trafiają z CDN, czyli sieci serwerów rozstawionych blisko użytkowników [3].
- **Kolejka zadań i procesy w tle** robią to, na co użytkownik nie musi czekać: rozsyłają post do feedów i wysyłają powiadomienia [3].
- **Analiza i rekomendacje.** Modele uczenia maszynowego wybierają treści do zakładki Explore. W 2019 roku liczyły 90 milionów predykcji na sekundę [7].

### Trzy rzeczy, które dzieją się po dotknięciu ekranu

**Dodajesz zdjęcie.** Plik trafia do magazynu plików, a jego opis (autor, data, adres pliku) do PostgreSQL. Serwer odkłada do kolejki zadanie „dopisz post do feedów obserwujących” i od razu odpowiada, że post dodano. Resztę robią procesy w tle.

**Otwierasz aplikację.** Serwer pobiera gotową listę postów do feedu. Szczegóły każdego posta bierze z pamięci podręcznej, a gdy ich tam nie ma, z bazy. Same zdjęcia telefon pobiera z najbliższego serwera CDN.

**Dotykasz serduszka.** System zapisuje, kto polubił post, i zmienia liczbę polubień. To wygląda na najprostszą operację w całej aplikacji, a potrafiło zatrzymać cały serwis.

### Problemy

1. **Zdjęcie gwiazdy spowalnia cały serwis.** Gdy Justin Bieber dodawał zdjęcie, tysiące osób naraz je otwierały i lubiły. Każde polubienie unieważniało licznik w pamięci podręcznej, a wiele serwerów jednocześnie kazało bazie liczyć polubienia od nowa poleceniem `SELECT COUNT(*)`. Jedno takie liczenie trwało setki milisekund [5]. Mike Krieger znał identyfikator konta Biebera na pamięć, bo tak często widział go przy awariach [9].
2. **Dane nie mieszczą się na jednym serwerze.** Już w 2011 roku przybywało ponad 25 zdjęć i 90 polubień na sekundę. Zespół postanowił rozdzielić dane na wiele serwerów PostgreSQL. Wtedy zwykły klucz z autonumeracją przestał wystarczać, bo dwa serwery nadałyby ten sam numer dwóm różnym zdjęciom [4].
3. **Komentarz widać w jednym regionie, a w innym nie.** Po uruchomieniu kilku centrów danych każde miało własną pamięć podręczną. Komentarz dodany w jednym regionie nie odświeżał pamięci w drugim [5].
4. **Awaria całego centrum danych.** W 2012 roku burza w stanie Wirginia wyłączyła prawie połowę serwerów Instagrama. Mały zespół odbudowywał system przez 36 godzin [5].
5. **Wolny profil (założenie).** Wyświetlenie 20 najnowszych postów jednego autora trwa kilka sekund, bo baza przegląda całą tabelę postów.
6. **Raporty obciążają bazę (założenie).** Dział marketingu chce co tydzień dostawać listę najpopularniejszych hashtagów w każdym kraju. Uruchamia zapytanie na tej samej bazie, z której korzysta aplikacja.

## Pytania

### Pytania podstawowe

- **Pytanie 11:** Przedstaw zalety i wady relacyjnej bazy danych na przykładzie Instagrama. Dlaczego obok PostgreSQL działa tam Cassandra?
- **Pytanie 12:** Wyjaśnij, czym jest relacyjny model danych. Zaproponuj tabele dla użytkowników, postów, obserwowania, polubień i komentarzy. Wskaż klucze i związki.

### Pytania sprawdzające

- **Pytanie 21:** Czym różni się indeks grupowany od niegrupowanego? Jaki indeks rozwiąże problem 5 (wolny profil)?
- **Pytanie 22:** Czym jest transakcja i co oznacza skrót ACID? Pokaż to na przykładzie polubienia zdjęcia.

### Pytania analityczne

- **Pytanie 31:** Wyjaśnij, skąd bierze się problem 1 (zdjęcie gwiazdy). Zaproponuj rozwiązanie w bazie danych i w pamięci podręcznej.
- **Pytanie 32:** Jak rozłożyć relacyjną bazę Instagrama na wiele serwerów i centrów danych (problemy 2, 3 i 4)? Jakie są alternatywy?

### Pytania oceniające - do wyboru jedno

- **Pytanie 41:** Feed można przygotować wcześniej, w chwili dodania posta, albo składać dopiero wtedy, gdy użytkownik otwiera aplikację. Oceń oba sposoby i wybierz rozwiązanie dla Instagrama.
- **Pytanie 42:** Porównaj przygotowanie raportu z problemu 6 w relacyjnej bazie danych i w Apache Spark. Które rozwiązanie wybierzesz i dlaczego?

## Źródła

1. Wikipedia, „Instagram”: https://en.wikipedia.org/wiki/Instagram
2. Wikipedia, „Timeline of Instagram”: https://en.wikipedia.org/wiki/Timeline_of_Instagram
3. High Scalability, „Instagram Architecture: 14 Million Users, Terabytes of Photos”, streszczenie wpisu inżynierów Instagrama z 2011 r.: https://highscalability.com/instagram-architecture-14-million-users-terabytes-of-photos/
4. Instagram Engineering, „Sharding & IDs at Instagram”, 2011: https://instagram-engineering.com/sharding-ids-at-instagram-1cf5a71e5a5c
5. Instagram Engineering, „Instagration Pt. 2: Scaling our infrastructure to multiple data centers”, 2015: https://instagram-engineering.com/instagration-pt-2-scaling-our-infrastructure-to-multiple-data-centers-5745cbad7834
6. Instagram Engineering, „Open-sourcing a 10x reduction in Apache Cassandra tail latency”, 2018: https://instagram-engineering.com/open-sourcing-a-10x-reduction-in-apache-cassandra-tail-latency-d64f86b43589
7. Meta AI, „Powered by AI: Instagram's Explore recommender system”, 2019: https://ai.meta.com/blog/powered-by-ai-instagrams-explore-recommender-system/
8. TechCrunch, „Instagram now has 3 billion monthly active users”, 2025: https://techcrunch.com/2025/09/24/instagram-now-has-3-billion-monthly-active-users-will-test-features-to-help-users-control-their-feeds
9. Wired, „How Instagram Solved Its Justin Bieber Problem”, 2015: https://www.wired.com/2015/11/how-instagram-solved-its-justin-bieber-problem/
