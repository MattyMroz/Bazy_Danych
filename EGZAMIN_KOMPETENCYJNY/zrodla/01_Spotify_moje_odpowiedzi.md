# Egzamin kompetencyjny - część pisemna (egzamin próbny)

> Wersja 1: odpowiedzi oddane na WIKAMP 13.11.2026 (plik „Pytanie 11.dotx”), przepisane bez zmian.

| Pole | Wartość |
|---|---|
| Imię i nazwisko studenta | Mateusz Mróz |
| Nr indeksu | 251190 |
| Kierunek studiów / specjalność | Informatyka / Eksploracja, analiza i bazy danych |
| Poziom studiów | studia I stopnia |
| Tytuł przypadku | Egz. PRÓBNY SPOTIFY Przykład |

## Pytania podstawowe

### Pytanie 11: Przedstaw wady i zalety relacyjnych baz danych na przykładzie serwisu Spotify.

Wady i zalety relacyjnych baz danych:

Wady:
- mogą się nie nadawać do prostych aplikacji

Zalety:
- grupowanie danych w wierszach
- indeksowanie statyczne
- spełnienie zasad ACID
- możliwość zobaczenia na diagramie połączeń relacyjnych danych
- podział danych na grupy tematyczne
- możliwość przechowywania danych nie strukturalnych typu audio
- czytelności

### Pytanie 12: Wyjaśnij znaczenie terminu: relacyjny model bazy danych - podaj przykład takiego modelu.

Relacyjny model bazy danych – to model w którym dane są pogrupowane w tabele tematyczne, każda tabela zawiera informację o danym obiekcie. Takie łączą się ze sobą poprzez tak zwane relacje które określają jak dane łączą się ze sobą. Baza relacyjna pozwala prześledzić łączenie danych, tworzyć zapytania złożone z wielu tabel co umożliwia zaawansowane wyszukiwanie i filtrowanie danych. Jest to niezwykle przydatne gdy danych mamy dużo i muszą one być poukładane w sposób logiczny odzwierciedlając założenia biznesowe, co przekłada się na projektowanie systemu który realnie rozwiązuje problemy.

### Pytanie 13: Przedstaw potrzebę wykorzystania bazy relacyjnej i platformy Hadoop na przykładzie aplikacji Spotify. Do czego stosuje się tego typu systemy?

Serwis spotify jako, że składa się z wielu mikro-serwisów, a także na agreguje wielkie i dane także nie strukturalne a także dla wygody zarządzania wymaganiami biznesowymi stosuje relacyjny sposób.

Jako że jest to platforma, która specjalizuje się w dystrybucji muzyki, logicznym jest, że kładą duży nacisk na poprawne wyszukiwanie danych w bazie. Zapewniają to miedzy innymi : Collaborative Filtering, Natural language Processing, analiza ścieżek dźwiękowych utworów – te i inne narzędzie by działać muszą być ciągle strojeone pod nowe utwory na wielkiej liczbie danych, do takich operacji przydatny jest Hadoop. Wraz z cała otoczką związaną z przechowywaniem i przetwarzaniem BigDATA. A dzięki wykorzystaniu brokera kafka dane z serwerów szybko i bezpiecznie trafiają do użytkowników końcowych + są tam różnego rodzaju optymalizacjie np. ceche itp. które zmieszają ruch z serwerów głównych. Zastosowanie też Technologii Hadoop pozwala na zmieranie logów co może być przydatne dla poprawiania algorytmów, naprawy błędów, badania preferencji userów co przekłada się na coraz lepsze wykonywanie i rozwijania aplikacji.

## Pytania sprawdzające

### Pytanie 21: Dlaczego i do czego w bazach danych wykorzystuje się procedury wyzwalane?

Procedury wyzwalane – są stosowane w celu wykonywania danego kodu w czasie danej akcji / operacji – pozwala to na dodatkowe sprawdzanie danych, wykonywania dodatkowych operacji niezbędnych do poprawnego działania bazy, oraz dbałość o ACID danych. Procedury są bardzo ważną częścią działania bazy przy modyfikacji danych w bazie.

### Pytanie 22: Czym się różni indeks grupowany od indeksu niegrupowanego?

Indeks grupowy różni się tym do nie grupowego tym , że grupowy służy do grupowania zestawów danych podzielanych ta tak zwane grupy, a niegrupowy odnosi się do indeksowania pojedynczych rekordów w bazie.

### Pytanie 23: Co to są metadane? Do czego można je wykorzystać.

Metadane to dane które user nie widzi na co dzień, ale są przydatne z punktu widzenia programistów. Metadane to dane które stanowią inną warstwę informacji, która jest ma zastosowanie w różnych obszarach np. do podejmowania decyzji, zbierania logów i informacji o zachowaniu usera. Można je wykorzystać do profilowanie użytkowników, zbierania informacji o nich i na podstawie nich budować np. modele predykcyjne które poprawią konwersjie sprzedaży dla danej firmy. Metadane to są nie odmownie potrzebne do podejmowania decyzji i pozwalają mapować kim jest jak się zachowuje i jakie mogą być przyszłe zachowania potencjalnych użytkowników.

## Pytania analityczne

### Pytanie 31: Zaproponuj strategię wykonywania kopii bezpieczeństwa w bazach relacyjnych i nierelacyjnych.

Po pierwsze trzeba mieć system backupowy, który zbiera wszystkie logi zmian i transakcji w bazie w celu jej odtworzenia.

Po drugie potrzebujemy ustawić harmonogram robienia takiego zrzutu, oraz ustalić miejsce kopii.

Po trzecie miejsce kopii powinno znajdować się fizycznie na innym urządzaniu i stosować jedną z mechanik replikacji danych typu RIDE.

Po czwarte dane można dzielić na różne sposoby w zależności od ważności i ilości danych można tworzyć wiele instancji kopii, lub dzielić informacje miedzy wuloma wolumenami lub partycjonować je.

Kopia bezpieczeństwa powinna być automatycznie robiona według harmonogramu a replikacja najlepiej jakby była na 2 lub więcej urządzeniach.

Gdy z jakiegoś powodu baza nie będzie mogą zrealizować zlecenia, backap powoduje, że będziemy w stanie odzyskać większość jak nie wszystkie informacje i jak najszybciej przywrócić ciągłe działanie serwera.

### Pytanie 32: Przedstaw i omów możliwości przechowywania danych w rozproszonym systemie baz danych (model relacyjny). Jakie alternatywne rozwiązania w stosunku do takiego rozwiązania można zastosować?

Możliwości przechowywania danych w systemie rozproszonym bez danych -> relacyjnych są następujące:
- składowanie danych różnych modalności i w różnym stopniu uporządkowania
- możliwość kopii baz w celu rozłożenia obciążenia serwerów
- możliwość działania i komunikacji na różnych silnikach bazy danych, co powoduje możliwość zarządzania rozproszonymi w różnych systemach
- łączenie wielu systemów i współdzielenie informacji między różnymi systemami
- ACID
- bezpieczeństwo danych = replikacja i robienie kopii zapasowych

Alternatywnie można zastosować bezy nie relacyjne które w swojej złożoności składają się z danych które są zabrane w tak zwane „”

### Pytanie 33: Porównaj technikę dostępu do danych w oparciu odwzorowanie obiektowej architektury systemu informatycznego na relacyjną bazę danych (ORM) oraz alternatywne rozwiązania?

Architektura ORM vs NIE ORM
- bazuje na tabelach które zbierają rekordy – bazuje na dokumentach
- ma relacje – nie ma relacji
- łatwe skalowanie – trudne skalowanie
- działa z wieloma silnikami bez danych – trudno połączyć dane w niestrukturalnych bazach

## Pytania oceniające - do wyboru jedno z następujących pytań

### Pytanie 41: Porównaj na przykładzie analizę danych w oparciu o relacyjny model danych oraz przetwarzanie w oparciu o platformę programistyczną dla obliczeń rozproszonych Apache Spark?

### Pytanie 42: W jakim celu przeprowadzana jest automatyzacja zadań w bazach danych i co w ramach takich zadań można realizować?

### Pytanie 43: Podaj na przykładzie serwisu Spotify - co mogło by się stać gdyby w bazach danych nie było możliwości przeprowadzania transakcji? Określ czym jest transakcja i jak może być ona realizowana. Oceń różne podejścia do tego problemu w systemach relacyjnych i nierelacyjnych.

> W oddanym pliku nie ma odpowiedzi na żadne z pytań oceniających.
