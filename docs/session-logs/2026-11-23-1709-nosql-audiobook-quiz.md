---
kind: session
status: ready-to-resume
updated: 2026-11-23T23:46:12Z
transcript: ~/.claude/projects/c--Users-MattyMroz-Desktop-PROJECTS-Bazy-Danych/1a86f7a5-2939-4c4c-bf16-3a4d062469d7.jsonl
---

# Punkt wznowienia: NoSQL — audiobook, quiz ABCD (pełny i 300), GitHub Pages, Lab 3

## Cel

Przygotowanie do testu ABCD z „Bazy New/NoSQL” (60 pytań, teoria i składnia; zakres: cały wykład `NoSQL/Wykład/NoSQL.pdf` oraz laby 1–3). Wszystko zamówione jest zrobione i jest na `main` oraz na GitHub Pages. Nic nie jest w toku.

## Skille do wczytania

1. `ship` (behawioralny): przy każdej dalszej zmianie, która ma trafić na `main`. Globalny CLAUDE.md: poza repo `agents` scala się przez `gh pr merge <nr> --squash` z tytułem i opisem PR, nie przez `ship.py merge`.
2. `commit` (behawioralny): wiadomości commitów i pełna postać opisu PR.

## Czytaj przy wznowieniu

Wszystko poniżej jest na `main` (wypchnięte, scalone).

1. `NoSQL/Wykład/NoSQL_slajdy.md` (ON DEMAND, 9258 linii, 348 KB, ok. 120 tys. tokenów, NIGDY w całości): transkrypcja 352 slajdów; szukaj `^## Slajd NNN` i czytaj ok. 60 linii. Działy (linie): 1: 1–1202, 2: 1203–2407, 3: 2408–4103, 4: 4104–5844, 5: 5845–6386, 6: 6387–7375, 7: 7376–7847, 8: 7848–9258.
2. `NoSQL/Wykład/NoSQL_audiobook.md` (ON DEMAND, 662 KB, 91 tys. słów, NIGDY w całości): pełny audiobook (~12 h). Działy `# N.` w liniach 7, 500, 936, 1555, 1892, 2203, 2652, 2959.
3. `NoSQL/Wykład/NoSQL_audiobook_krotki.md` (ON DEMAND, 15 520 słów, ~2 h): krótki audiobook, 8 działów, każdy z „Do zapamiętania”.
4. `NoSQL/Wykład/NoSQL_quiz.md` (ON DEMAND, 540 KB, NIGDY w całości): pełny quiz, 1151 pytań. Działy `## N.` w liniach 21, 1540, 2839, 4729, 6312, 7381, 9253, 10295, 12164.
5. `NoSQL/Wykład/NoSQL_quiz_300.md` (ON DEMAND): 300 pytań wybranych z pełnego quizu po numerach (bez przepisywania), nowa numeracja. Działy: 28, 32, 36, 29, 17, 32, 17, 49, laby 60.
6. `NoSQL/quiz/index.html`, `quiz.json` (pełny, moduły `n1`–`n9`), `quiz_300.json` (moduły `k1`–`k9`): strona quizu z wyborem „Zestaw” (domyślnie 300, localStorage `nosql-set`, moduł `nosql-mod`).
7. `NoSQL/Lab3/lab03_big.mongodb.js`: rozwiązanie „lab 3 big file”: treść `lab 3 big file.txt` 1:1 (linie `PLIK:` i link zakomentowane), pod każdym punktem zapytania, formatowanie: `find(filtr, projekcja)` w osobnych liniach, każdy etap `aggregate` w osobnej linii.
8. `NoSQL/Wykład/NoSQL.pdf` (20 MB): wykład; wyjątek w `.pre-commit-config.yaml` (`check-added-large-files` exclude).
9. Skrypty (scratchpad sesji, nietrwałe): `md2json.py <md> <json> [prefiks]` (MD quizu → JSON strony) i `pick_quiz.py <pełny quiz> <katalog z pick_*.txt> <wyjście>` (składa quiz z numerów). Gdy znikną, odtwórz z opisu: parsują `## N.`, `###`/`####` (topic), `**N.M. …**`, `- A) …`, `**X** — …` w `<details>`.

## Głos użytkownika

- 2026-11-23 (zlecenie główne, fragmenty): „Agentów Sonnet trzeba puścić i żeby one przekonwertowały tego PDF-a na plik markdownowy … ułożone jako audiobook … bardzo długi, wyczerpujący … bardzo długi quiz … Jest 60 pytań. Pytania są o teorię i o składnie … pogrupowane na tematy. Według tego, jak jest zrobiony wykład.”
- 2026-11-23: „Ale quiz powinien być jako strona internetowa. Jak poprzednio zrobiłeś, na przykład w Big Data.”
- 2026-11-23: „zrób te quiz na github pages”, potem „scal”; skutek: PR #3 scalony, Pages z `main` (root, `.nojekyll`).
- 2026-11-23: „zrób prosto lab 3 big file.txt”, „lab 3 big file.txt to + roznie i koniec”, „POWIEDZIEŁ KURWA 1:1 txt”, potem prośba o poprawne formatowanie; skutek: punkt 7 wyżej. Użytkownik nie chce w tym pliku komentarzy poza treścią zadań.
- 2026-11-23: „To za dużo tego jest. 12 godzin wyszło tego audiobooka. Wyszło 900 pytań czy ileś. Czy ty jesteś poważny?”, potem „2 do 1,5, tutaj do 2 godzin … 300 pytań, ale to, co jest obecnie, to nie usuwaj.” Skutek: krótkie wersje obok pełnych.
- 2026-11-23: „Napraw wszystko, skomituj, puszuj na mainie, wszystko ma być i ten quiz ma być na internecie, na GitHub Pages.” oraz „Wykład też. PDF.” Skutek: PR #4 scalony (`b816ec6`), z PDF.
- Otwarte pytania: brak.

## Stan repo / środowiska

- repo: `c:/Users/MattyMroz/Desktop/PROJECTS/Bazy_Danych`, branch `main`, HEAD `b816ec6` (= `origin/main`).
- working tree: czysty (`git status` pusty).
- kopie robocze: tylko główna.
- gałęzie scalone, jeszcze nieusunięte (lokalnie i na GitHubie): `bigdata-nauka` (stara historia z trailerami AI, PR #2 zamknięty), `feat/study-materials` (PR #3), `feat/lab3-big-simple` (PR #4). Można je usunąć po słowie użytkownika.
- GitHub Pages: włączone, źródło `main` /, build `b816ec6` = built. Quiz: https://mattymroz.github.io/Bazy_Danych/NoSQL/quiz/

## Weryfikacja

- `quiz_300.json` (node): 9 modułów, 300 pytań, 0 bez 4 opcji, odpowiedzi lub wyjaśnienia.
- strona lokalnie w Chrome: domyślnie zestaw 300 (dział 1: 28), przełączenie na pełny (113), powrót i zmiana modułu działają.
- Pages po scaleniu: `quiz/`, `quiz_300.json`, `quiz.json` → 200; strona zawiera `quiz_300.json`.
- `node --check` na `lab03_big.mongodb.js`: bez błędów składni.
- CI PR #4: success.
- Nie uruchomiono: zapytań z labów w MongoDB (Docker wyłączony); pełnego odsłuchu/czytania audiobooków.

## Ślepe uliczki

- `prek run --all-files` lokalnie na Windows oznacza ok. 140–170 plików jako zmienione (różnice CRLF/LF, `git diff` pusty). Nie uruchamiać na całym repo; poprawiać tylko pliki wskazane przez CI (`prek run --files …`). Gdy już się stanie: `git add -u` czyści status bez zmian w treści (strażnik blokuje `git restore .`).
- Pliki ze skryptów Pythona (`md2json.py`) kończą się bez nowej linii i z CRLF; przed commitem `prek run --files` na nich.
- Strażnik blokuje zapis plików z powłoki (`sed -i`, heredoc do pliku): pliki pisać narzędziem Write/Edit.

## Ustalenia merytoryczne (przekazane użytkownikowi)

- Słabe pytania pełnego quizu (wykluczone z zestawu 300, w pełnym niepoprawione): 3.70 (`find(null, {})` też zwraca wszystko, możliwe dwie dobre odpowiedzi), 3.92 (myląca opcja z „wyłącznie”), 6.48, 6.135, 8.38, 4.11, 4.105.
- Dział 9 (laby) nie ma pytań o walidację schematu.

## Następny krok

1. Brak zadań w toku. Czekać na polecenie użytkownika.
2. [REKOMENDACJA, tylko na słowo] usunąć scalone gałęzie `bigdata-nauka`, `feat/study-materials`, `feat/lab3-big-simple` lokalnie i na GitHubie.
