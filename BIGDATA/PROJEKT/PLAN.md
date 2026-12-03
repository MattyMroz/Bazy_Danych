# Projekt Big Data: plan wykonania (wersja prosta)

Pojęcia, mapa materiałów i opis danych: [NOTATKI.md](NOTATKI.md). Wymagania: [projekt.txt](projekt.txt).
Kod: prywatne repozytorium https://github.com/MattyMroz/ai4i-bigdata (Jakub `kubamaz` zaproszony z prawem zapisu), sklonowane tutaj jako `ai4i-bigdata/` (ignorowane przez `Bazy_Danych`).

Rozdział repozytoriów: do `ai4i-bigdata` idzie tylko gotowy kod do oceny, jego README i sprawozdanie. Plan, notatki i wszystko robocze zostaje tutaj, w `Bazy_Danych`.
Obrona: na zajęciach za tydzień (ok. 9.12.2026), bo na Teamsach później realnie najwyżej 4.

Zasada: najprościej, jak się da. Mało plików, kod po kolei od góry do dołu, komentarze po polsku, zero „architektury”. Plik pisany do słuchania: bez tabel i rysunków.

Plan przeszedł niezależną recenzję w roli czepialskiego prowadzącego. Jej wnioski są wpisane niżej, a liczby z niej sprawdziłem na danych.

## 1. Dla kogo i po co, czyli wymagania biznesowe

**Użytkownik.** Brygadzista albo planista utrzymania ruchu na hali z frezarkami. Patrzy na stronę z alertami i wydaje polecenia operatorom maszyn.

**Decyzja, którą podejmuje dzięki systemowi.** Przy alercie: zatrzymać maszynę przed następną operacją i wymienić narzędzie, sprawdzić chłodzenie albo zmienić obroty, czy pracować dalej. Dlatego przy każdym alercie strona podaje jedną sugerowaną czynność, na przykład „sprawdź chłodzenie” przy przegrzaniu albo „wymień narzędzie” przy przeciążeniu.

**Koszty pomyłek.** Przeoczona awaria to nieplanowany postój, zniszczony detal, czasem uszkodzone wrzeciono. Fałszywy alarm to kilka minut przeglądu. Przyjmujemy jawne założenie, że przeoczenie kosztuje dziesięć razy więcej niż fałszywy alarm. Prawdziwych kosztów nie znamy i mówimy to wprost. Wniosek: ważniejsze jest wyłapanie awarii niż brak fałszywych alarmów, ale alarmów nie może być tyle, żeby ludzie zaczęli je ignorować.

**Miara sukcesu.** Na zbiorze testowym model wyłapuje co najmniej 80 procent awarii, a co najmniej 8 na 10 alertów jest prawdziwych. Liczby potwierdzamy po treningu.

**Co system robi.** Ocenia ryzyko awarii dla każdego odczytu na bieżąco, pokazuje alert z rodzajem i sugerowaną czynnością, przyjmuje odczyty z czujnika, z generatora i wpisane ręcznie, odrzuca błędne odczyty, co minutę podsumowuje pracę hali.

**Czego system świadomie nie robi.** Nie przewiduje, za ile minut maszyna się zepsuje, tylko ocenia bieżący odczyt. Nie łączy się z prawdziwymi czujnikami. Nie przewiduje awarii losowych, bo z definicji się nie da. Nie uczy się ponownie w trakcie pracy. Nie ma logowania ani uprawnień. Nie trzyma trwałej historii poza Kafką.

## 2. Cel i tezy (wymaganie 1)

Cel: program, który na bieżąco ocenia, czy frezarka zaraz się zepsuje, i pokazuje to na stronie razem z tym, co zrobić.

Każda teza dostaje w sprawozdaniu werdykt „potwierdzona” albo „obalona” i liczbę.

1. Z pięciu odczytów najmocniej z awarią wiąże się moment obrotowy. Sprawdzamy korelacją i ważnością cech. Wstępnie: korelacja momentu 0,19, zużycia narzędzia tylko 0,11.
2. Cechy fizyczne (różnica temperatur, moc, zużycie razy moment) poprawiają model. Sprawdzamy eksperymentem: ten sam model z tymi cechami i bez nich.
3. Las losowy wypada lepiej niż regresja logistyczna, bo awarie powstają przez przekroczenie progów. Sprawdzamy porównaniem na walidacji.
4. Produkty typu L psują się częściej niż M i H. Wstępnie potwierdzone: L 3,92 procent, M 2,77, H 2,09.
5. Model sam odkrywa reguły, według których autor wygenerował awarie, choć nikt mu ich nie podał. Sprawdzamy: najważniejsze cechy modelu to właśnie te z reguł, a wynik modelu zbliża się do wyniku samych reguł.

## 3. Jak to działa, opowiedziane po kolei

Wyobraź sobie halę z kilkoma frezarkami. Każda maszyna ma czujniki, które co chwilę mierzą pięć rzeczy: temperaturę powietrza, temperaturę procesu, obroty wrzeciona, moment obrotowy i to, ile minut pracuje już narzędzie. My nie mamy prawdziwej hali, więc udaje ją program `producer.py`. Wysyła odczyty dalej, dokładnie tak, jak wysyłałby je czujnik.

Każdy odczyt to krótka wiadomość w formacie JSON. Ma swój numer `id`, numer maszyny `maszyna_id`, czas pomiaru, typ produktu i pięć wartości z czujników. Numer maszyny jest potrzebny, bo w danych go nie ma, a alert musi wskazać, którą maszynę zatrzymać.

Odczyt trafia do Kafki. Kafka to taka poczta: przyjmuje wiadomości, układa je w kolejce i trzyma, dopóki ktoś ich nie odbierze. Kolejka nazywa się topic. Nasz pierwszy topic nazywa się „odczyty”. Kluczem wiadomości jest numer maszyny, więc odczyty jednej maszyny zawsze idą po kolei.

Z topicu „odczyty” czyta Spark, czyli program `stream.py`. Spark bierze każdy nowy odczyt i przepuszcza go przez zapisany model. Model to jeden gotowy łańcuch: najpierw dolicza trzy wielkości fizyczne (różnicę temperatur, moc i obciążenie narzędzia), potem ocenia, czy grozi awaria i z jakim prawdopodobieństwem. Ponieważ cechy liczy ten sam łańcuch przy treningu i na strumieniu, nie mogą się rozjechać. Spark odsyła wynik do drugiego topicu Kafki, o nazwie „predykcje”. Przy okazji co minutę liczy podsumowanie: ile było odczytów, ile alertów, ile odrzuconych wiadomości i jaki był średni moment obrotowy.

Z topicu „predykcje” czyta back-end, czyli program `app.py` napisany w FastAPI. Back-end to pośrednik między Kafką a przeglądarką. Każdą nową predykcję od razu przekazuje stronie.

Strona `index.html` to front-end. Pokazuje ostatnie odczyty, wykres na żywo, podsumowanie minutowe i czerwone alerty, gdy model przewiduje awarię. Przy alercie pisze rodzaj i sugerowaną czynność. Rodzaj bierze się z reguł z opisu zbioru i tak jest podpisany: „spełniona reguła przegrzania”. Gdy model alarmuje, a żadna reguła nie pasuje, strona pisze uczciwie: „model wskazuje ryzyko, rodzaj nieznany”. Na stronie jest formularz do wpisania własnego odczytu, przyciski „Start” i „Stop” czujnika oraz jeden przycisk „wyślij awarię” z listą rodzajów. Odczyt z formularza idzie przez back-end do Kafki i przechodzi całą drogę jak każdy inny.

Model powstaje wcześniej, w programie `train.py`. Spark wczytuje tam plik CSV z jawnie podanym schematem, nadaje kolumnom proste nazwy, zapisuje dane w formacie Parquet, trenuje i porównuje modele, a najlepszy zapisuje na dysk razem z małym plikiem JSON, w którym są próg alarmu i zakresy wartości z treningu. Ten model wczytuje potem `stream.py`.

Obok jest notatnik `analiza.ipynb`. W nim oglądamy dane: ile jest awarii, jak wyglądają rozkłady, co z czym się wiąże. Stamtąd biorą się wykresy i wnioski do sprawozdania.

Wszystko uruchamia jedna komenda: `docker compose up`. Docker stawia Kafkę i nasze programy w kontenerach, więc na żadnym komputerze nie trzeba instalować Javy, Sparka ani Kafki.

## 4. Jak wybieramy najlepszy model

Tu jest najgroźniejsze pytanie obrony, więc rozpisane krok po kroku.

**Podział danych.** Raz, z ustalonym ziarnem losowania: 60 procent do nauki, 20 do walidacji, 20 do testu. Podział warstwowy, czyli awarie i nie-awarie dzielimy osobno, żeby w każdej części był ten sam odsetek awarii. W teście będzie około 68 awarii i tę liczbę podajemy, bo tłumaczy rozrzut wyników.

**Miara.** Do wyboru modelu PR-AUC, czyli pole pod krzywą precyzji i czułości. Nadaje się przy rzadkich awariach. Przy ustalonym progu podajemy czułość (ile awarii wyłapał), precyzję (ile alertów było prawdziwych) i F1. Trafność, czyli accuracy, pokazujemy tylko po to, żeby pokazać, że kłamie.

**Dwa modele bazowe, z którymi się porównujemy.** Pierwszy zawsze mówi „brak awarii”: ma 96,6 procent trafności i nie wyłapuje ani jednej awarii. To dowód, że trafność się nie nadaje. Drugi to trzy reguły z opisu zbioru zapisane jako zwykłe warunki. Na całym pliku wyłapują 287 z 339 awarii, czyli 84,7 procent, bez ani jednego fałszywego alarmu (sprawdzone).

**Pułap.** Pozostałe 52 awarie to w większości awarie losowe i awarie zużycia narzędzia, które wypadają w przypadkowym momencie. Żaden model ich wiarygodnie nie przewidzi, więc czułość powyżej około 85 procent jest praktycznie nieosiągalna. Mówimy to sami, zanim zapyta prowadzący.

**Po co w takim razie uczenie maszynowe.** Reguły znamy tylko dlatego, że zbiór jest syntetyczny i autor je opisał. W prawdziwej fabryce nikt ich nie zna. Model odkrywa je sam z danych, co pokazuje teza 5.

**Modele.** Regresja logistyczna, drzewo decyzyjne i las losowy z MLlib. Rzadkie awarie dostają większą wagę (`weightCol`). Las ma najwyżej małą siatkę ustawień, czyli kilka wariantów liczby drzew i głębokości.

**Próg alarmu.** Dobieramy go na walidacji, nigdy na teście: najwyższa precyzja przy czułości co najmniej 80 procent.

**Test.** Liczony raz, na samym końcu, dla zwycięzcy i obu modeli bazowych.

**Do tezy 2.** Zwycięski model jeszcze raz bez cech fizycznych, na tej samej walidacji.

**Interpretacja.** Ważność cech z lasu i zdanie, czy model sam znalazł zmienne z reguł.

**Gotowe zdanie na obronę.** „Wybraliśmy model X, bo na walidacji miał najwyższe PR-AUC. Próg ustawiliśmy tak, żeby wyłapać co najmniej 80 procent awarii. Na teście wyłapał Y z 68 awarii, a same reguły Z. Więcej się nie da, bo pozostałe awarie są losowe z konstrukcji zbioru.” Liczby X, Y i Z wstawimy po treningu.

## 5. Czujnik i mały generator

Jeden program `producer.py` z dwoma trybami.

**Tryb pliku** odtwarza wiersze z CSV. Przyjmuje wiersz startowy i tempo. To ważne, bo dane są ułożone w czasie: zużycie narzędzia rośnie z wiersza na wiersz, a większość przegrzań leży w wierszach od 4000 do 4999. Przy tempie jednego wiersza na sekundę od początku pliku pierwsze przegrzanie przyszłoby po ponad godzinie. Na demo startujemy więc od wiersza 4000 albo z większym tempem.

**Tryb generatora** losuje nowe odczyty z zakresów z danych i sam oznacza awarie według reguł z opisu zbioru. Przyjmuje liczbę odczytów i tempo, więc na polecenie „wygenerujcie tysiąc rekordów” wynik jest od razu. Każda maszyna ma licznik zużycia narzędzia, który rośnie z odczytu na odczyt i zeruje się przy wymianie, żeby narzędzie nie „odmładzało się” między odczytami. Generator umie też na żądanie stworzyć odczyt konkretnej awarii, czyli przegrzania, mocy albo przeciążenia. Z tego korzysta przycisk „wyślij awarię”.

Uwaga do obrony: generator oznacza awarie tymi samymi regułami, których uczy się model. Dlatego na danych z generatora nie mierzymy jakości modelu. Generator służy tylko do pokazania przepływu, a jakość mierzymy na teście z oryginalnego pliku. Mówimy to pierwsi.

To też lekcja z projektu RBZ, który dostał czwórkę między innymi za brak generatora.

## 6. Scenariusze poprawne, czyli nasze „procedury”

To ten sam pomysł co w projekcie z Oracle: każda czynność w systemie ma swój gotowy kod i swoje wywołanie. Tam były to procedury w pakietach, tutaj są to adresy back-endu (każdy z przyciskiem na stronie) i kilka komend. Nikt nie wpisuje niczego ręcznie do Kafki ani do Sparka. W sprawozdaniu każdy scenariusz ma ten sam układ: co chcemy zrobić, jak to wywołać, co powinno wyjść i co faktycznie wyszło, ze zrzutem ekranu.

- **Uruchom system**: `docker compose up`. Wstają Kafka, Spark, back-end i strona. Programy czekają, aż Kafka będzie gotowa, zamiast się wywracać.
- **Przygotuj dane i wytrenuj model**: komenda uruchamiająca `train.py`. Powstaje Parquet, porównanie modeli z modelami bazowymi i zapisany zwycięzca z plikiem progu.
- **Włącz czujnik z pliku**: „Start” z wierszem startowym i tempem. Na stronie płyną odczyty.
- **Włącz generator**: „Start” w trybie generatora. Odczyty płyną bez końca.
- **Wygeneruj zadaną liczbę odczytów**: na przykład tysiąc w szybkim tempie. Podsumowanie minutowe pokazuje, ile odczytów na sekundę przeszło przez system.
- **Zatrzymaj czujnik**: „Stop”. Odczyty przestają płynąć.
- **Wyślij odczyt ręcznie**: formularz. Wynik dla tego odczytu pojawia się po kilku sekundach.
- **Wyślij awarię wybranego rodzaju**: przycisk z listą rodzajów. Pojawia się alert z właściwym rodzajem i sugerowaną czynnością.
- **Zobacz alerty i podsumowanie minutowe**: strona główna.

## 7. Scenariusze błędne, które obsługujemy kodem

Każdy kosztuje kilka linii, a prowadzący może o niego poprosić.

- **Błędny odczyt przez formularz albo API**: wartość niemożliwa (ujemne obroty, temperatura poniżej zera bezwzględnego), brak pola, tekst zamiast liczby albo typ produktu inny niż L, M i H. Back-end odrzuca go z komunikatem po polsku i nic nie trafia do Kafki.
- **Śmieci wysłane prosto do Kafki, z pominięciem back-endu**: na przykład wpisane narzędziem konsolowym Kafki w kontenerze. Spark nie umie ich odczytać jako JSON, więc je odrzuca, nie przerywa pracy i liczy w podsumowaniu jako „odrzucone”.
- **Brak modelu na dysku**: `stream.py` kończy się od razu zdaniem „brak modelu, uruchom najpierw train.py”, a nie kilometrem błędów Javy.
- **Kafka niedostępna**: pokazujemy na żywo, zatrzymując jej kontener. Czujnik i back-end nie padają, tylko ponawiają połączenie. Formularz odpowiada „Kafka niedostępna, spróbuj za chwilę”, a strona pokazuje stan połączenia. Po ponownym starcie Kafki Spark czyta dalej od miejsca zapisanego w checkpoincie i niczego nie gubi.
- **Odczyt spoza zakresu danych uczących, ale fizycznie możliwy**: na przykład obroty 3500. System go ocenia, ale oznacza „poza zakresem danych uczących, wynik niepewny”, bo drzewa i lasy nie wiedzą nic o wartościach, których nie widziały.
- **Pusty strumień**: po „Stop” podsumowanie pokazuje zero odczytów, a strona pisze „brak odczytów od N sekund” zamiast zamrożonego wykresu.
- **Zduplikowany odczyt**: zapis do Kafki może czasem dostarczyć wiadomość dwa razy. Wynik modelu się nie zmienia, a strona po numerze `id` pokazuje alert tylko raz.

## 8. Ograniczenia, które opisujemy w sprawozdaniu, bez kodu

- Po restarcie back-endu alerty z czasu przerwy nie pojawią się na stronie, choć zostają w Kafce.
- Jeden broker Kafki bez kopii zapasowych, świadomie, bo to środowisko pokazowe. W produkcji byłyby co najmniej trzy.
- Kolejność wiadomości jest gwarantowana tylko dla jednej maszyny.
- Model nie uczy się ponownie na nowych danych, więc gdyby maszyny zaczęły pracować inaczej, trzeba go przetrenować ręcznie.
- Awarie losowe i większość awarii zużycia narzędzia są nieprzewidywalne z założenia zbioru.
- Dane są syntetyczne, więc na prawdziwej maszynie reguły byłyby inne.
- 10 000 wierszy to nie są duże dane. Sparka uzasadnia strumień: dane napływają bez końca, liczone są małymi paczkami, a więcej maszyn obsługuje się dołożeniem partycji i wykonawców bez zmiany kodu.
- Walidacji krzyżowej nie robimy, dla prostoty. Jeden stały podział ma większy rozrzut wyników i to mówimy.

**Dlaczego wiemy, że to działa.** Każdy scenariusz z oczekiwanym wynikiem to jednocześnie sprawdzenie. Kilka testów automatycznych sprawdza, że generator tworzy awarie zgodne z regułami i że back-end odrzuca błędne odczyty. Jeden skrypt przechodzi scenariusz „wyślij awarię” od początku do końca i sprawdza, że alert przyszedł; na obronie odpalamy go przy prowadzącym. Pozostałe scenariusze przechodzimy ręcznie przed obroną i zapisujemy wynik ze zrzutem ekranu w sprawozdaniu.

**Zasada, która pilnuje rozmiaru kodu:** piszemy tylko kod, który ma swój scenariusz. Czego nie umiemy pokazać jako scenariusza, tego nie piszemy, bo nie obronimy. Z tego powodu wypadły: zakładka z wynikami modeli na stronie (wyniki są w sprawozdaniu i w wyniku `train.py`) oraz osobne przyciski dla każdej awarii.

## 9. Pytania z obrony i nasze odpowiedzi

- **„Dodajcie przy mnie rekord.”** Formularz na stronie, wynik po kilku sekundach.
- **„Wygenerujcie dane.”** Generator z liczbą odczytów i tempem.
- **„Pokażcie, gdzie w kodzie dzieje się X.”** Mamy mapę „scenariusz, plik, funkcja” w sprawozdaniu i na slajdzie. Obaj znamy całą mapę, nie tylko swoją połowę.
- **„Czy to w ogóle są duże dane?”** Nie, pół megabajta, i mówimy to wprost. Sparka uzasadnia strumień bez końca i możliwość dołożenia maszyn bez zmiany kodu. Pokazujemy generator w szybkim tempie i licznik odczytów na sekundę.
- **„Po co ML, skoro trzy ify dają 85 procent bez pomyłek?”** Bo te ify znamy tylko z opisu syntetycznego zbioru. W fabryce nikt ich nie zna, a model odkrył je sam, co widać po ważności cech.
- **„Skąd wiecie, że to najlepszy model?”** Gotowe zdanie z rozdziału 4.
- **„Czy generator z tymi samymi regułami to nie błędne koło?”** Tak, dlatego na danych z generatora nie mierzymy jakości, tylko pokazujemy przepływ.
- **„Co się stanie, gdy padnie Kafka?”** Pokazujemy na żywo: zatrzymujemy kontener, system czeka, po starcie czyta dalej.
- **„Co, gdy padnie Spark albo back-end?”** Spark wraca od checkpointu i nic nie gubi. Back-end wraca od bieżącego miejsca, więc alerty z przerwy nie trafią na stronę, ale zostają w Kafce.
- **„Kim jest użytkownik i po co mu to?”** Rozdział 1: brygadzista utrzymania ruchu, decyzja o zatrzymaniu maszyny, sugerowana czynność przy alercie.
- **„Jaki próg i dlaczego?”** Najwyższa precyzja przy czułości co najmniej 80 procent, dobrany na walidacji, bo przeoczenie kosztuje więcej niż fałszywy alarm.
- **„Wyślijcie śmieci prosto do Kafki.”** Spark je odrzuca i liczy, nie przerywa pracy.
- **„Którą maszynę mam zatrzymać?”** Każdy alert ma numer maszyny.
- **„To »dlaczego« daje model czy wasz if?”** Reguła z opisu zbioru i tak to podpisujemy. Gdy żadna nie pasuje, piszemy „rodzaj nieznany”.
- **„Jak liczycie podsumowanie minutowe, skoro dane nie mają czasu?”** Czas nadaje producent przy wysyłce, a Spark liczy okna po tym czasie ze znakiem wodnym.
- **„Gdzie jest PyCharm?”** Na obronie otwieramy projekt w PyCharmie.
- **„Dlaczego Parquet, a nie CSV?”** Format kolumnowy ze schematem i kompresją, szybciej czyta wybrane kolumny, natywny dla Sparka.
- **„Temat mówi o rodzaju awarii, a model mówi tylko tak albo nie.”** Rodzaj wskazujemy według reguł z opisu zbioru. Osobnego modelu na rodzaj nie robimy, bo awarii losowych i zużycia i tak by nie przewidział.

## 10. Pliki w repozytorium

- `README.md`: po polsku, co to jest i jak uruchomić w trzech komendach.
- `compose.yaml`: lista kontenerów, czyli Kafka, Jupyter, stream, producer i app.
- `Dockerfile`: przepis na nasz obraz z Pythonem, Javą i PySparkiem, jeden do wszystkiego.
- `pyproject.toml`: lista bibliotek dla uv.
- `data/ai4i2020.csv`: dane.
- `analiza.ipynb`: notatnik z analizą i wykresami.
- `train.py`: przygotowanie danych, trening i porównanie modeli, zapis najlepszego.
- `producer.py`: udawany czujnik, z plikiem albo z generatorem.
- `stream.py`: Spark na strumieniu, czyli model na żywo.
- `app.py`: back-end.
- `static/index.html`: strona, czyli HTML, styl i skrypt w jednym pliku.
- `tests/`: kilka testów generatora i odrzucania błędnych odczytów oraz skrypt scenariusza awarii od początku do końca.
- `docs/`: sprawozdanie w Wordzie, jego PDF i slajdy.

## 11. Kolejność pracy

Krok pierwszy: Docker i Kafka. Gotowe, gdy wiadomość testowa przejdzie przez topic.

Krok drugi: notatnik z analizą i `train.py`. Gotowe, gdy mamy porównanie trzech modeli i zapisany najlepszy.

Krok trzeci: `producer.py` z generatorem i `stream.py`. Gotowe, gdy odczyt z awarią daje alert w topicu „predykcje”.

Krok czwarty: back-end i strona. Gotowe, gdy alerty pojawiają się na stronie na żywo, a formularz działa.

Krok piąty: sprawozdanie w Wordzie i slajdy. Gotowe, gdy każde wymaganie z `projekt.txt` ma swój rozdział.

Krok szósty: próba na laptopie od zera.

Krok siódmy: próbna obrona. Jeden pyta pytaniami z rozdziału 9, drugi odpowiada i pokazuje w kodzie, potem zamiana.

O czasie: kod pisze agent, więc kroki od pierwszego do czwartego to jedna albo dwie sesje pracy, a sprawozdanie i slajdy kolejna. Najwięcej czasu zajmie nam co innego: uruchomienie i sprawdzenie, czy działa, przeczytanie kodu tak, żeby umieć go obronić, i poprawki w sprawozdaniu. Ryzyko jest jedno: połączenie Sparka z Kafką może wymagać kilku podejść, zanim wersje pakietów się zgrają.

## 12. Sprawozdanie

Word, potem PDF. Rozdziały po kolei, każdy odpowiada punktowi z `projekt.txt`:

1. Wymagania biznesowe: użytkownik, decyzja, koszty pomyłek, miara sukcesu, co system robi i czego nie robi (rozdział 1 planu).
2. Cel i tezy, z werdyktem i liczbą przy każdej tezie (wymaganie 1).
3. Dobór i opis danych, bardzo dokładnie (wymagania 2a i 2b): skąd są i kto je zrobił, licencja, czym są dane syntetyczne i dlaczego wtórne, każda kolumna z jednostką, zakresem i rolą, rodzaje awarii z regułami i ich sprawdzeniem na danych, ułożenie w czasie i skupienie przegrzań w wierszach 4000-4999, anomalie w etykietach i decyzja, co z nimi robimy (zostawiamy, bo przewidujemy samą kolumnę awarii), które kolumny wyrzucamy i dlaczego. Materiał jest w [NOTATKI.md](NOTATKI.md), w części o zbiorze danych.
4. Strumień przez Kafkę (wymaganie 2c): format wiadomości, klucz, topiki, czas, co się dzieje przy awarii brokera.
5. Analiza i przygotowanie danych (wymagania 3a i 3b): wykresy z notatnika, ETL w Sparku ze schematem, Parquet.
6. Uczenie modelu (wymaganie 3c): całość rozdziału 4 planu z wynikami.
7. Architektura i działanie: opowieść z rozdziału 3 planu i mapa „scenariusz, plik, funkcja”.
8. Scenariusze poprawne i błędne: każdy w układzie „co, jak wywołać, co powinno wyjść, co wyszło”, ze zrzutem ekranu.
9. Ograniczenia.
10. Wnioski dla decyzji (wymaganie 4): co brygadzista zyskuje i jak ma używać alertów.
11. Źródła: zbiór na UCI z DOI i artykuł Matzki z konferencji AI4I 2020, dokumentacja Spark Structured Streaming i integracji z Kafką, dokumentacja MLlib dla klasyfikatorów i ewaluatorów, dokumentacja Kafki, dokumentacja FastAPI, źródło o mierze PR-AUC przy rzadkich klasach, materiały z wykładu.

Wzór układu: `ROBD_ORACLE/Projekt_v8/Raport_MusicSchoolDB.pdf` (strona tytułowa, spis treści, rozdziały od nowej strony, scenariusze krok po kroku).

## 13. Prezentacja

Slajdy HTML, zbudowane na tych samych scenariuszach, żeby opowieść i demo szły razem:

1. Problem i użytkownik: hala, awaria, koszt postoju.
2. Dane w trzech zdaniach i jeden wykres.
3. Jak to działa: opowieść od czujnika do strony.
4. Wybór modelu: modele bazowe, zwycięzca, pułap, gotowe zdanie.
5. Demo na żywo: start, awaria, alert, błędny odczyt, zatrzymanie Kafki.
6. Tezy z werdyktami.
7. Ograniczenia i wnioski dla decyzji.
8. Mapa „scenariusz, plik, funkcja” jako slajd zapasowy na pytania o kod.

## 14. Konta i narzędzia

- GitHub: repozytorium gotowe, Jakub zaproszony.
- Docker Desktop: jest na komputerze; na laptopie i u Jakuba trzeba go zainstalować. Nic więcej: Java, Spark i Kafka siedzą w kontenerach.
- Konta Spark nie ma: Spark to biblioteka. Databricks, Azure i Colab nie są potrzebne.
- Edytor: VS Code do pracy, PyCharm na obronie, bo wymaganie wymienia go wprost. To zwykły projekt Pythona, otwiera go każde IDE.
- Wersje Sparka i pakietu łączącego Sparka z Kafką przypinamy dokładnie i muszą być zgodne (Scala 2.13, ta sama wersja Sparka).

## 15. Oddanie

- Obrona na zajęciach za tydzień; oddajemy sprawozdanie i link do repozytorium w Moodle (link w [projekt.txt](projekt.txt)).
