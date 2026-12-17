# Studium przypadku: Instagram - aplikacja do dzielenia się zdjęciami

| Pole | Wartość |
|---|---|
| Kierunek / specjalność | Informatyka / Eksploracja, analiza i bazy danych |
| Poziom studiów | studia I stopnia |
| Czas | 120 min na przygotowanie, potem rozmowa z komisją |
| Liczba odpowiedzi | 7: po dwie na poziomie podstawowym, sprawdzającym i analitycznym oraz jedna oceniająca, do wyboru z dwóch |

> Historia i liczby pochodzą z publicznych źródeł, oznaczonych numerami w nawiasach i wypisanych na końcu. Architektura jest uproszczona, a sytuacje z części „Problemy do rozwiązania” są hipotetyczne.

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

Obserwowanie działa w jedną stronę. Konto może być publiczne albo prywatne. Posty z konta prywatnego widzą tylko osoby, które właściciel zaakceptował.

### Jak działa system

![Uproszczona architektura Instagrama](img/instagram_architektura.svg)

- **Serwery aplikacji** są napisane w Pythonie, we frameworku Django. Nie przechowują danych, więc łatwo dołożyć kolejne [3][5].
- **PostgreSQL** to relacyjna baza danych. Trzyma użytkowników, opisy zdjęć, komentarze i polubienia [3][4][5].
- **Cassandra** to rozproszona baza NoSQL. Instagram używa jej od 2012 roku, między innymi do feedu, skrzynki wiadomości i wykrywania oszustw. Zastąpiła tam bazę Redis, która musiała mieścić wszystkie dane w pamięci RAM [6].
- **Memcached** to pamięć podręczna (cache). Trzyma w RAM-ie wyniki, o które serwery pytają najczęściej, na przykład liczbę polubień [5].
- **Magazyn plików i CDN.** Zdjęcia i filmy nie leżą w bazie danych. Leżą w magazynie plików (na początku Amazon S3), a do telefonu trafiają z CDN, czyli sieci serwerów rozstawionych blisko użytkowników [3].
- **Kolejka zadań i procesy w tle** robią to, na co użytkownik nie musi czekać: rozsyłają post do feedów i wysyłają powiadomienia [3].
- **Analiza i rekomendacje.** Modele uczenia maszynowego wybierają treści do zakładki Explore. W 2019 roku liczyły 90 milionów predykcji na sekundę [7].

Główne tabele w bazie relacyjnej można przedstawić tak:

![Główne tabele i związki między nimi](img/instagram_tabele.svg)

### Co dzieje się w systemie

**Dodanie zdjęcia.** Plik trafia do magazynu plików, a jego opis (autor, data, adres pliku) do PostgreSQL. Serwer odkłada do kolejki zadanie „dopisz post do feedów obserwujących” i od razu odpowiada, że post dodano. Resztę robią procesy w tle.

**Otwarcie aplikacji.** Serwer pobiera gotową listę postów do feedu. Szczegóły każdego posta bierze z pamięci podręcznej, a gdy ich tam nie ma, z bazy. Same zdjęcia telefon pobiera z najbliższego serwera CDN.

**Polubienie posta.** System zapisuje, kto polubił post, zwiększa liczbę polubień i usuwa starą wartość z pamięci podręcznej. Pod popularnym postem wiele osób robi to w tej samej chwili.

### Problemy do rozwiązania

1. **Powtarzające się dane.** Jeden z zespołów zapisał posty w tabeli, w której każdy wiersz zawiera też nazwę i e-mail autora oraz listę hashtagów. Po zmianie e-maila część wierszy ma stary adres, a część nowy.
2. **Obciążenie bazy odczytami.** Najpopularniejsze posty i liczby polubień są odczytywane tysiące razy częściej, niż się zmieniają. Baza odpowiada coraz wolniej.
3. **Niespójna ochrona prywatności.** Każda aplikacja (telefon, przeglądarka, panel obsługi) sama sprawdza, czy wolno pokazać post z konta prywatnego. W jednej z nich pominięto ten warunek.
4. **Błędy przy wzajemnym obserwowaniu.** Gdy dwie osoby w tej samej chwili zaczynają obserwować się nawzajem, jedna z operacji czasem kończy się błędem bazy danych.
5. **Kosztowne usuwanie Stories.** Stories są widoczne przez 24 godziny. Jedno nocne polecenie usuwa miliony wygasłych wierszy i spowalnia w tym czasie aplikację.
6. **Spadek liczby polubień.** Raport pokazuje, że liczba polubień w Polsce zmalała z dnia na dzień o 20%. Dzień wcześniej udostępniono nową wersję aplikacji na Androida.
7. **Nietrafne rekomendacje.** Nowi użytkownicy rzadko wracają do zakładki Explore, bo nie widzą w niej nic dla siebie.
8. **Usuwanie kont.** Dane jednego użytkownika są w wielu systemach: w bazie relacyjnej, w Cassandrze, w pamięci podręcznej, w plikach i w danych do analiz. Firma nie ma jednej zasady ich usuwania.

## Pytania

### Pytania podstawowe

- **Pytanie 11:** Na czym polega normalizacja i kiedy w serwisie takim jak Instagram warto od niej świadomie odstąpić?
- **Pytanie 12:** Jaką rolę pełni pamięć podręczna w systemie o dużej przewadze odczytów nad zapisami? Jakie niesie ryzyko?

### Pytania sprawdzające

- **Pytanie 21:** Jak widoki, procedury składowane i uprawnienia pomagają chronić treści z kont prywatnych?
- **Pytanie 22:** Czym jest zakleszczenie transakcji? Wyjaśnij, jak powstaje przy wzajemnym obserwowaniu i jak mu zapobiec.

### Pytania analityczne

- **Pytanie 31:** Zaproponuj sposób przechowywania i usuwania treści, które wygasają po 24 godzinach.
- **Pytanie 32:** Liczba polubień spadła z dnia na dzień o 20%. Jak ustalić, czy to zmiana zachowania użytkowników, czy błąd?

### Pytania oceniające - do wyboru jedno

- **Pytanie 41:** Oceń rekomendowanie treści na podstawie zachowań podobnych użytkowników oraz na podstawie cech samych treści. Które podejście wybierzesz dla zakładki Explore?
- **Pytanie 42:** Oceń trzy sposoby realizacji żądania usunięcia konta: usunięcie danych, oznaczenie ich jako usunięte i anonimizację. Który wybierzesz?

## Źródła

1. Wikipedia, „Instagram”: https://en.wikipedia.org/wiki/Instagram
2. Wikipedia, „Timeline of Instagram”: https://en.wikipedia.org/wiki/Timeline_of_Instagram
3. High Scalability, „Instagram Architecture: 14 Million Users, Terabytes of Photos”, streszczenie wpisu inżynierów Instagrama z 2011 r.: https://highscalability.com/instagram-architecture-14-million-users-terabytes-of-photos/
4. Instagram Engineering, „Sharding & IDs at Instagram”, 2011: https://instagram-engineering.com/sharding-ids-at-instagram-1cf5a71e5a5c
5. Instagram Engineering, „Instagration Pt. 2: Scaling our infrastructure to multiple data centers”, 2015: https://instagram-engineering.com/instagration-pt-2-scaling-our-infrastructure-to-multiple-data-centers-5745cbad7834
6. Instagram Engineering, „Open-sourcing a 10x reduction in Apache Cassandra tail latency”, 2018: https://instagram-engineering.com/open-sourcing-a-10x-reduction-in-apache-cassandra-tail-latency-d64f86b43589
7. Meta AI, „Powered by AI: Instagram's Explore recommender system”, 2019: https://ai.meta.com/blog/powered-by-ai-instagrams-explore-recommender-system/
8. TechCrunch, „Instagram now has 3 billion monthly active users”, 2025: https://techcrunch.com/2025/09/24/instagram-now-has-3-billion-monthly-active-users-will-test-features-to-help-users-control-their-feeds
