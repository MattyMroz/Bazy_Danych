# Projekt Big Data: plan wykonania (wersja prosta)

Pojęcia, mapa materiałów i opis danych: [NOTATKI.md](NOTATKI.md). Wymagania: [projekt.txt](projekt.txt).
Kod: prywatne repozytorium https://github.com/MattyMroz/ai4i-bigdata (Jakub `kubamaz` zaproszony z prawem zapisu), sklonowane tutaj jako `ai4i-bigdata/` (ignorowane przez `Bazy_Danych`).

Rozdział repozytoriów: do `ai4i-bigdata` idzie tylko gotowy kod do oceny, jego README i sprawozdanie. Plan, notatki i wszystko robocze zostaje tutaj, w `Bazy_Danych`.
Obrona: na zajęciach za tydzień (ok. 9.12.2026), bo na Teamsach później realnie najwyżej 4.

Zasada: najprościej, jak się da. Mało plików, kod po kolei od góry do dołu, komentarze po polsku, zero „architektury”. Plik pisany do słuchania: bez tabel i rysunków.

## 1. Cel i tezy (wymaganie 1)

Cel: program, który na bieżąco ocenia, czy frezarka zaraz się zepsuje, i pokazuje to na stronie.

Tezy:

1. Moment obrotowy i zużycie narzędzia najmocniej wiążą się z awarią.
2. Proste cechy fizyczne (różnica temperatur, moc, zużycie × moment) poprawiają model.
3. Las losowy wypada lepiej niż regresja logistyczna, bo awarie powstają przez przekroczenie progów.
4. Produkty typu L psują się częściej niż M i H.

## 2. Jak to działa, opowiedziane po kolei

Wyobraź sobie halę z frezarkami. Każda maszyna ma czujniki, które co chwilę mierzą pięć rzeczy: temperaturę powietrza, temperaturę procesu, obroty wrzeciona, moment obrotowy i to, ile minut pracuje już narzędzie. My nie mamy prawdziwej hali, więc udaje ją program `producer.py`. Co sekundę bierze jeden wiersz z pliku z danymi i wysyła go dalej, dokładnie tak, jak wysyłałby go czujnik.

Odczyt trafia do Kafki. Kafka to taka poczta: przyjmuje wiadomości, układa je w kolejce i trzyma, dopóki ktoś ich nie odbierze. Kolejka nazywa się topic. Nasz pierwszy topic nazywa się „odczyty”.

Z topicu „odczyty” czyta Spark, czyli program `stream.py`. Spark bierze każdy nowy odczyt, dolicza trzy proste wielkości fizyczne (różnicę temperatur, moc i obciążenie narzędzia) i pokazuje to wszystko wcześniej wytrenowanemu modelowi. Model odpowiada, czy grozi awaria i z jakim prawdopodobieństwem. Spark odsyła tę odpowiedź do drugiego topicu Kafki, o nazwie „predykcje”. Przy okazji co minutę liczy podsumowanie, na przykład ile było alertów i jaki był średni moment obrotowy.

Z topicu „predykcje” czyta back-end, czyli program `app.py` napisany w FastAPI. Back-end to pośrednik między Kafką a przeglądarką. Każdą nową predykcję od razu przekazuje stronie.

Strona `index.html` to front-end. Pokazuje ostatnie odczyty, wykres na żywo i czerwone alerty, gdy model przewiduje awarię. Przy alercie pisze też, dlaczego: na przykład „za mała różnica temperatur przy niskich obrotach, czyli przegrzanie”. Na stronie jest formularz, w którym można wpisać własny odczyt, oraz przycisk „wyślij losową awarię”. Odczyt z formularza idzie przez back-end z powrotem do Kafki i przechodzi całą drogę jak każdy inny.

Model powstaje wcześniej, w programie `train.py`. Spark wczytuje tam plik CSV, czyści dane, zapisuje je w formacie Parquet, trenuje trzy modele (regresję logistyczną, drzewo decyzyjne i las losowy), porównuje je i zapisuje najlepszy na dysk. Ten zapisany model wczytuje potem `stream.py`.

Obok jest notatnik `analiza.ipynb`. W nim oglądamy dane: ile jest awarii, jak wyglądają rozkłady, co z czym się wiąże. Stamtąd biorą się wykresy i wnioski do sprawozdania.

Wszystko uruchamia jedna komenda: `docker compose up`. Docker stawia Kafkę i nasze programy w kontenerach, więc na żadnym komputerze nie trzeba instalować Javy, Sparka ani Kafki.

## 3. Mały generator danych

Zostaje, w małej wersji, bo mało kosztuje, a dużo daje. Nie jest osobnym programem, tylko drugim trybem `producer.py`. W pierwszym trybie producent odtwarza wiersze z pliku. W drugim losuje nowe odczyty z tych samych zakresów co w danych i sam wylicza, czy to awaria, według reguł z opisu zbioru. Dzięki temu strumień nigdy się nie kończy, przycisk „wyślij losową awarię” ma skąd brać dane, a na pytanie „skąd bierzecie nowe dane” mamy gotową odpowiedź. To też lekcja z projektu RBZ, który dostał czwórkę między innymi za brak generatora. Koszt to około 40 linii kodu.

Generatora milionów wierszy do pokazania skali nie robimy. Prowadzący go nie wymaga, a do uzasadnienia Sparka wystarczy strumień.

## 4. Scenariusze użycia, czyli nasze „procedury”

To ten sam pomysł co w projekcie z Oracle: każda czynność, którą da się zrobić w systemie, ma swój gotowy kod i swoje wywołanie. Tam były to procedury w pakietach, tutaj są to adresy back-endu (każdy ma też przycisk na stronie) i kilka komend. Nikt nie wpisuje niczego ręcznie do Kafki ani do Sparka. W sprawozdaniu każdy scenariusz ma ten sam układ: co chcemy zrobić, jak to wywołać, co powinno wyjść i co faktycznie wyszło.

Scenariusze:

- **Uruchom system**: komenda `docker compose up`. Powinny wstać Kafka, Spark, back-end i strona.
- **Przygotuj dane i wytrenuj model**: komenda uruchamiająca `train.py`. Powinien powstać plik Parquet, porównanie trzech modeli i zapisany najlepszy model.
- **Włącz czujnik**: przycisk „Start” albo wywołanie startu czujnika z wyborem trybu, czyli odtwarzanie pliku albo generator. Na stronie powinny zacząć płynąć odczyty.
- **Zatrzymaj czujnik**: przycisk „Stop”. Odczyty przestają płynąć.
- **Wyślij odczyt ręcznie**: formularz na stronie. Wynik modelu dla tego odczytu powinien pojawić się po kilku sekundach.
- **Wywołaj awarię wybranego rodzaju**: przyciski „przegrzanie”, „moc” i „przeciążenie”. Generator tworzy odczyt, który spełnia regułę tej awarii, a na stronie powinien pojawić się alert z właściwym powodem.
- **Zobacz alerty i podsumowanie z ostatniej minuty**: strona główna, dane z back-endu.
- **Zobacz wyniki modeli**: zakładka z porównaniem modeli z treningu.
- **Wyślij błędny odczyt**: na przykład ujemne obroty. Back-end powinien go odrzucić z komunikatem po polsku, zamiast wpuścić śmieci do Kafki.

**Dlaczego wiemy, że to działa.** Każdy scenariusz z oczekiwanym wynikiem to jednocześnie sprawdzenie. Część z nich robimy automatycznie: kilka testów sprawdza, że generator tworzy awarie zgodne z regułami i że back-end odrzuca błędne odczyty, a jeden skrypt przechodzi scenariusz „wywołaj awarię” od początku do końca i sprawdza, że alert przyszedł. Na obronie możemy go uruchomić przy prowadzącym.

**Zasada, która pilnuje rozmiaru kodu:** piszemy tylko kod, który ma swój scenariusz. Jeśli czegoś nie umiemy pokazać jako scenariusza, nie piszemy tego, bo nie obronimy.

## 5. Pliki w repozytorium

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
- `docs/`: sprawozdanie w Wordzie, jego PDF i slajdy.

## 6. Kolejność pracy

Krok pierwszy: Docker i Kafka. Gotowe, gdy wiadomość testowa przejdzie przez topic.

Krok drugi: notatnik z analizą i `train.py`. Gotowe, gdy mamy porównanie trzech modeli i zapisany najlepszy.

Krok trzeci: `producer.py` z generatorem i `stream.py`. Gotowe, gdy odczyt z awarią daje alert w topicu „predykcje”.

Krok czwarty: back-end i strona. Gotowe, gdy alerty pojawiają się na stronie na żywo, a formularz działa.

Krok piąty: sprawozdanie w Wordzie i slajdy. Gotowe, gdy każde wymaganie z `projekt.txt` ma swój rozdział.

Krok szósty: próba na laptopie od zera.

O czasie: kod pisze agent, więc kroki od pierwszego do czwartego to jedna albo dwie sesje pracy, a sprawozdanie i slajdy kolejna. Najwięcej czasu zajmie nam co innego: uruchomienie i sprawdzenie, czy działa, przeczytanie kodu tak, żeby umieć go obronić, i poprawki w sprawozdaniu. Ryzyko jest jedno: połączenie Sparka z Kafką może wymagać kilku podejść, zanim wersje pakietów się zgrają.

## 7. Sprawozdanie

Układ idzie za wymaganiami z `projekt.txt`, rozdział na każdy punkt: cel i tezy, dobór i opis danych, ekstrakcja i analiza, uczenie modelu, strumień przez Kafkę, scenariusze użycia, wnioski dla decyzji, źródła.

Dane opisujemy bardzo dokładnie, bo to osobne wymaganie: skąd są i kto je zrobił, licencja, czym są dane syntetyczne i dlaczego wtórne, każda kolumna z jednostką, zakresem i rolą, rodzaje awarii z regułami i sprawdzeniem na danych, anomalie w etykietach, które kolumny wyrzucamy i dlaczego, oraz jak jednorazowy plik zamieniamy w strumień. Materiał do tego rozdziału jest już w [NOTATKI.md](NOTATKI.md), w części o zbiorze danych.

## 8. Konta i narzędzia

- GitHub: repozytorium gotowe, Jakub zaproszony.
- Docker Desktop: jest na komputerze; na laptopie i u Jakuba trzeba go zainstalować. Nic więcej: Java, Spark i Kafka siedzą w kontenerach.
- Konta Spark nie ma: Spark to biblioteka. Databricks, Azure i Colab nie są potrzebne.
- Edytor: VS Code (wymaganie wymienia PyCharm, ale to zwykły projekt Pythona, otwiera go każde IDE).

## 9. Oddanie

- Obrona na zajęciach za tydzień; oddajemy sprawozdanie i link do repozytorium w Moodle (link w [projekt.txt](projekt.txt)).
