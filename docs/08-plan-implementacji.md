# Plan sprintów i implementacji eBiblioteki

Plan opisuje kolejność przyszłej pracy. Wszystkie sprinty i zadania mają status
PLANNED. Nazwy skryptów, konfiguracji i plików stają się obowiązujące dopiero po
ich utworzeniu oraz zweryfikowaniu. Ten dokument nie jest historią wykonania.

## 1. Model pracy dydaktycznej

### 1.1 Sprint dydaktyczny

W projekcie słowo sprint oznacza iterację domykaną zakresem i dowodami, a nie
stałym terminem kalendarzowym. Jest to świadoma adaptacja szkoleniowa, nie pełny
proces Scrum.

Sprint:

- ma jeden cel możliwy do zademonstrowania;
- dostarcza spójny przyrost aplikacji albo infrastruktury jakości;
- zawiera zadania o jawnych zależnościach;
- kończy się dopiero po scaleniu zadań i przejściu gate'u sprintu;
- nie otrzymuje VERIFIED bez powtarzalnego dowodu.

Czas trwania nie jest kryterium zakończenia. Kryterium stanowią ukończony zakres,
testy, dokumentacja i działający scenariusz sprintu.

### 1.2 Zadanie

Zadanie jest najmniejszym samodzielnym przyrostem planowanym jako jeden Pull
Request. Każde zadanie:

- ma jednego właściciela będącego człowiekiem;
- może być realizowane z pomocą AI;
- ma stabilny identyfikator, cel, zakres, kryteria akceptacji i testy;
- zawiera konieczne zmiany kodu, migracji, testów i dokumentacji;
- kończy się obowiązkowym quality gate'em, commitem, pushem i PR-em;
- nie może wymagać scalenia niekompletnego lub świadomie zepsutego stanu.

Podzadania są listą technicznych czynności wewnątrz zadania. Nie otrzymują
osobnych PR-ów. Jeśli zadania nie da się rozsądnie przejrzeć w jednym PR-ze,
należy podzielić je przed rozpoczęciem pracy.


## 2. Planowanie just-in-time

Roadmapa w tym dokumencie ustala cele, kolejność i wstępny katalog zadań dla
całego projektu. Szczegóły implementacyjne przygotowuje się dla najbliższego
sprintu, aby plan nie zestarzał się przed powstaniem kodu.

### Przed rozpoczęciem sprintu

Właściciel lub zespół wykonuje refinement:

1. weryfikuje rezultat poprzedniego sprintu;
2. aktualizuje zależności i ryzyka;
3. dzieli zbyt duże zadania;
4. uzupełnia kryteria akceptacji i przypadki negatywne;
5. wiąże zadania z wymaganiami, przypadkami użycia i ADR-ami;
6. wskazuje migracje, kontrakty, dokumentację i rollback;
7. przypisuje jednego właściciela do każdego zadania;
8. ustala kolejność zadań oraz możliwość pracy równoległej;
9. potwierdza, że pierwsze zadania spełniają Definition of Ready.

Nie przygotowuje się z wyprzedzeniem szczegółowych list plików ani komend dla
odległych sprintów. Powstają one podczas refinementu po poznaniu rzeczywistej
struktury repozytorium.

### Podczas sprintu

- nowe odkrycie trafia do backlogu albo jawnej korekty zadania;
- rozszerzenie zakresu wymaga aktualizacji kryteriów i ponownej oceny PR-u;
- nie łączy się niepowiązanego refaktoru z funkcją;
- zależne zadanie zaczyna się z aktualnej gałęzi głównej po merge poprzednika;
- stacked PR jest wyjątkiem wymagającym jawnego uzasadnienia.

## 3. Obowiązkowy przepływ każdego zadania

Status zadania przechodzi przez:

~~~text
PLANNED
→ READY
→ IN_PROGRESS
→ LOCAL_GATE_PASSED
→ COMMITTED
→ PUSHED
→ PR_OPEN
→ CI_PASSED
→ REVIEWED
→ MERGED
→ VERIFIED
~~~

Statusy opisują przepływ pracy, a nie status domenowy aplikacji.

### 3.1 Sekwencja zakończenia zadania

1. Właściciel tworzy gałąź z aktualnej głównej gałęzi.
2. Implementuje wyłącznie zakres zadania wraz z testami i dokumentacją.
3. Uruchamia najwęższe testy podczas pracy.
4. Uruchamia lokalny quality gate odpowiedni do istniejącego stosu.
5. Przegląda pełny diff i usuwa zmiany przypadkowe.
6. Tworzy co najmniej jeden logiczny commit odnoszący się do ID zadania.
7. Po wymaganym potwierdzeniu wykonuje push gałęzi.
8. Otwiera PR powiązany z zadaniem i wypełnia checklistę dowodów.
9. Czeka na wymagane checki CI i usuwa przyczynę każdego błędu.
10. Wykonuje self-review; reviewer lub mentor zatwierdza PR, jeśli proces kursu
    zapewnia taką osobę.
11. Scala PR dopiero po przejściu wszystkich obowiązujących bramek.
12. Aktualizuje status zadania i zapisuje link do PR oraz dowody.

Push, utworzenie PR-u i merge nie są same w sobie testami. Są obowiązkowymi
punktami przepływu, które umożliwiają uruchomienie zdalnego gate'u i zachowanie
historii pracy.

### 3.2 Lokalny quality gate

Właściciel uruchamia wszystkie istniejące i istotne dla zadania kroki:

1. walidację konfiguracji;
2. format check;
3. typecheck;
4. lint;
5. testy jednostkowe zmienionego obszaru;
6. właściwe testy HTTP, PostgreSQL, storage albo komponentów;
7. build zmienionych pakietów;
8. migrację na czystej bazie, jeśli zmienia się schemat;
9. smoke zmienionego przepływu, jeśli jest uruchamialny;
10. skan sekretów w zakresie dostępnych narzędzi;
11. kontrolę dokumentacji i jakości diffu.

Krok, którego jeszcze nie ma w projekcie, jest oznaczony NOT_AVAILABLE wraz z
uzasadnieniem. Nie wolno oznaczyć go jako PASSED. Zadanie, które wprowadza dany
rodzaj artefaktu, powinno równocześnie dodać jego najwęższą kontrolę.

### 3.3 Gate Pull Requestu

CI odtwarza dostępny lokalny gate w czystym środowisku. Required checks rosną
razem z projektem. PR nie może zostać scalony, gdy:

- obowiązkowy check nie przeszedł;
- kryterium akceptacji nie ma dowodu;
- migracja nie ma opisu rollbacku;
- zmieniono kontrakt bez dokumentacji;
- diff zawiera sekret, prawdziwe dane lub niepowiązaną zmianę;
- uwaga review o błędzie pozostaje nierozstrzygnięta.

### 3.4 Gate sprintu

Sprint kończy się, gdy:

- wszystkie zadania celu sprintu są MERGED i VERIFIED;
- główny scenariusz sprintu działa na aktualnej głównej gałęzi;
- pełny dostępny pipeline przechodzi po integracji;
- dokumentacja i ADR-y opisują stan faktyczny;
- przeprowadzono demonstrację i zapisano wykryte ograniczenia;
- regresje lub dług techniczny mają jawne zadania w backlogu.

### 3.5 Identyfikowalność Git i PR

Planowana konwencja upraszcza późniejsze odtworzenie historii:

- gałąź: task/s5-t01-create-loan;
- temat commitu: S5-T01: implement manual loan creation;
- tytuł PR-u: [S5-T01] Manual loan creation;
- opis PR-u: cel, zakres, poza zakresem, testy, migracja, rollback, ryzyka i
  checklistę quality gate'u;
- rekord zadania po merge: link do PR-u, commit merge i dowody.

Nazwy są wzorcem do zatwierdzenia w S0-T01. Identyfikator zadania jest
obowiązkowy niezależnie od ostatecznej konwencji tekstowej.

## 4. Zależności sprintów

~~~text
Sprint 0 fundament i minimalne CI
  → Sprint 1 tożsamość i role
  → Sprint 2 publiczny katalog
  → Sprint 3 katalog bibliotekarza i prywatny PDF
  → Sprint 4 czytelnicy i domena wypożyczeń
  → Sprint 5 ręczne wypożyczenie bibliotekarza
  → Sprint 6 półka czytelnika i pobranie PDF
  → Sprint 7 release candidate i dowody systemowe
~~~

Nie odkłada się jakości, bezpieczeństwa ani dokumentacji do Sprintu 7. Ostatni
sprint scala i utwardza dowody tworzone od początku projektu.

## 5. Sprint 0 — fundament i egzekwowalna jakość

### Cel sprintu

Uruchomić minimalne monorepo, API i bazę wraz z CI zdolnym oceniać każdy kolejny
PR.

### Zadania

| ID | Wynik zadania | Zależność | Obowiązkowy dowód |
|---|---|---|---|
| S0-T01 | monorepo npm workspaces z jednym lockfile, TypeScript strict, formatter, lint, test runner, szablon PR i minimalny workflow | brak | lokalne skrypty oraz CI uruchomione w PR tego zadania |
| S0-T02 | developerskie kontenery workspace i PostgreSQL, non-root, healthcheck i konfiguracja z placeholderami | S0-T01 | clean start bez lokalnego Node.js i test UID procesu |
| S0-T03 | NestJS pod /api/v1, requestId, error envelope, allowlista wejścia, redagowany logger, /health, /ready i Clock | S0-T02 | testy HTTP z bazą dostępną i niedostępną oraz redakcja logu |
| S0-T04 | Prisma, pierwsza migracja, wzorzec repozytorium i szkielet idempotentnego seedu | S0-T03 | migracja oraz seed od pustej bazy i test połączenia z PostgreSQL |

### Gate sprintu

- nowy PR automatycznie uruchamia format, typecheck, lint, test i build;
- wymagane checki mogą blokować merge;
- główna gałąź przyjmuje zmiany przez PR, bez bezpośredniego pushu;
- /health działa bez bazy, a /ready rozróżnia dostępność zależności;
- migracje i seed uruchamiają się od pustej bazy;
- host nie wymaga lokalnego Node.js ani PostgreSQL.

## 6. Sprint 1 — tożsamość, sesja i role

### Cel sprintu

Zarejestrować READER, zalogować obie role i bezpiecznie odtworzyć oraz
unieważnić sesję.

### Zadania

| ID | Wynik zadania | Zależność | Obowiązkowy dowód |
|---|---|---|---|
| S1-T01 | User, Session, migracja, normalizacja e-maila i bezpieczne haszowanie | S0-T04 | test constraints, normalizacji i braku jawnego hasła |
| S1-T02 | atomowa rejestracja zawsze jako READER oraz idempotentny seed pierwszego LIBRARIAN | S1-T01 | test mass assignment roli, duplikatu i sekretu spoza repo |
| S1-T03 | login, /auth/me, Bearer guard oraz autoryzacja READER/LIBRARIAN | S1-T02 | testy 401, 403 i neutralnego błędu logowania |
| S1-T04 | rotacja refresh tokenu, rodziny sesji i wykrywanie reuse | S1-T03 | test rotacji, równoległych kart, starszej generacji i wygaśnięcia |
| S1-T05 | logout oraz ochrona CSRF operacji cookie | S1-T04 | test unieważnienia serwerowego, idempotencji logoutu i CSRF |
| S1-T06 | rate limiting auth, audyt zdarzeń sesji i redakcja danych | S1-T05 | test 429, wymaganych AuditEvent i braku tokenów w logu |
| S1-T07 | bazowa React/Vite SPA oraz frontend rejestracji, logowania, inicjalizacji sesji, profilu i wylogowania | S1-T06 | build SPA oraz test odświeżenia strony, formularzy i chronionej trasy |

### Gate sprintu

- publiczne API nie może utworzyć LIBRARIAN;
- access token nie trafia do trwałego storage przeglądarki;
- refresh token nie występuje jawnie w bazie ani logu;
- logout i wykrycie reuse unieważniają właściwą sesję lub rodzinę;
- główny przepływ auth działa po odświeżeniu SPA.

## 7. Sprint 2 — publiczny katalog

### Cel sprintu

Dostarczyć pierwszy pionowy przyrost użytkowy: publiczną listę i szczegóły
opublikowanych publikacji PDF.

### Zadania

| ID | Wynik zadania | Zależność | Obowiązkowy dowód |
|---|---|---|---|
| S2-T01 | Author, Category, Publication, PublicationPdf, relacje, indeksy i migracja | S1-T07 | constraints ISBN, slug i relacji na PostgreSQL |
| S2-T02 | prywatny adapter odczytu storage oraz idempotentny seed około 20 fikcyjnych PUBLISHED z bezpiecznymi PDF | S2-T01 | seed od pustej bazy i brak publicznej ścieżki PDF |
| S2-T03 | publiczne API słowników oraz listy publikacji z filtrami, sortowaniem i paginacją | S2-T02 | test DRAFT/WITHDRAWN, kombinacji filtrów i allowlisty query |
| S2-T04 | publiczne szczegóły publikacji i kontrolowany endpoint okładki | S2-T03 | test 404 dla DRAFT/WITHDRAWN oraz braku ujawnienia coverKey |
| S2-T05 | layout SPA, typed client, katalog, filtry w URL oraz wszystkie stany listy | S2-T03 | test loading, empty, error, success i odtworzenia URL |
| S2-T06 | szczegóły publikacji, okładka lub placeholder, responsywność i obsługa klawiaturą | S2-T04, S2-T05 | test bezpośredniej trasy i podstawowy audyt dostępności |

### Gate sprintu

- publicznie widoczne są wyłącznie PUBLISHED;
- każda PUBLISHED ma powiązany prywatny PDF;
- katalog nie zawiera ceny, liczby licencji ani akcji Wypożycz;
- filtry i nawigacja działają po bezpośrednim otwarciu URL;
- seed jest fikcyjny, deterministyczny i powtarzalny.

## 8. Sprint 3 — katalog bibliotekarza i prywatny PDF

### Cel sprintu

Pozwolić LIBRARIAN przygotować, opublikować i wycofać publikację bez
publicznego ujawnienia pliku.

### Zadania

| ID | Wynik zadania | Zależność | Obowiązkowy dowód |
|---|---|---|---|
| S3-T01 | API create/read/update autorów i kategorii | S2-T06 | test roli, walidacji i blokady niedozwolonego usunięcia |
| S3-T02 | widoki zarządzania autorami i kategoriami | S3-T01 | test formularzy, błędów i obsługi klawiaturą |
| S3-T03 | API tworzenia, listy, szczegółów i edycji DRAFT | S3-T01 | test mass assignment statusu, unikalności i relacji |
| S3-T04 | lista i formularz metadanych DRAFT | S3-T03 | test stanów widoku, edycji relacji i konfliktów |
| S3-T05 | bezpieczny upload lub zastąpienie PDF do 25 MiB tylko w DRAFT z kompensacją | S3-T03 | test rozmiaru, MIME, sygnatury, traversal, symlink i awarii zapisu |
| S3-T06 | publikacja kompletnej pozycji, wycofanie i audyt przejść | S3-T05 | test maszyny stanów i rollbacku audytu |
| S3-T07 | UI uploadu, checklisty publikacji, wycofania i potwierdzeń | S3-T04, S3-T06 | test DRAFT/PUBLISHED/WITHDRAWN, błędów PDF i klawiatury |

### Gate sprintu

- storageKey i ścieżka nie opuszczają backendu;
- PUBLISHED wymaga metadanych, autora, kategorii i PDF;
- PDF opublikowanej pozycji nie może zostać po cichu zastąpiony;
- WITHDRAWN znika publicznie, lecz nie usuwa danych ani PDF;
- wszystkie mutacje wymagają LIBRARIAN i zostawiają wymagany audyt.

## 9. Sprint 4 — czytelnicy i domena wypożyczeń

### Cel sprintu

Udostępnić read-only wybór czytelnika oraz zaimplementować reguły czasu Loan
niezależnie od transportu HTTP.

### Zadania

| ID | Wynik zadania | Zależność | Obowiązkowy dowód |
|---|---|---|---|
| S4-T01 | paginowana lista i szczegóły wyłącznie READER z wyszukiwaniem | S3-T07 | test 403, filtra roli i braku danych wrażliwych |
| S4-T02 | widoki listy i szczegółów czytelnika bez operacji mutujących konto | S4-T01 | test URL, pustego stanu i braku niedozwolonych akcji |
| S4-T03 | Loan, constraints, indeksy, storedStatus i migracja | S4-T01 | migracja oraz test relacji RETURNED–returnedAt |
| S4-T04 | czysta funkcja effectiveStatus, kontrolowany Clock i walidacja dat | S4-T03 | test przed, równo i po dueAt oraz stref czasowych |
| S4-T05 | projekcje historii i filtry ACTIVE/RETURNED/EXPIRED | S4-T04 | test jednej chwili now oraz zachowania zapisany ACTIVE–efektywny EXPIRED |

### Gate sprintu

- LIBRARIAN może tylko wyszukiwać i odczytywać READER;
- EXPIRED nie jest zapisywany i nie istnieje cron ani worker;
- startAt <= now, dueAt > now i dueAt > startAt są testowane na granicach;
- RETURNED ma pierwszeństwo przed dueAt;
- wszystkie odczyty używają tej samej funkcji efektywnego statusu.

## 10. Sprint 5 — ręczne wypożyczenie bibliotekarza

### Cel sprintu

Domknąć cały przepływ LIBRARIAN: wybór czytelnika i publikacji, utworzenie Loan,
lista, szczegóły oraz wcześniejszy zwrot.

### Zadania

| ID | Wynik zadania | Zależność | Obowiązkowy dowód |
|---|---|---|---|
| S5-T01 | POST Loan z walidacją dat, READER, PUBLISHED, PDF, createdBy i audytem | S4-T05 | testy błędów dat, ról, statusów publikacji i 201 |
| S5-T02 | ochrona aktywnego duplikatu przez SERIALIZABLE i ograniczony retry | S5-T01 | równoległy test PostgreSQL: jeden sukces i jeden 409 |
| S5-T03 | listy i szczegóły stored/effective status | S5-T02 | test filtrów, paginacji i pełnej historii pary |
| S5-T04 | atomowy wcześniejszy zwrot oraz audyt | S5-T03 | test zwrotu, podwójnego zwrotu i wyścigu z dueAt |
| S5-T05 | lista, filtry i szczegóły wypożyczeń w UI LIBRARIAN | S5-T03 | test paginacji, statusów i odświeżenia EXPIRED |
| S5-T06 | formularz wyboru czytelnika i publikacji oraz utworzenia Loan | S5-T02, S5-T05 | test błędów polowych, 409, double submit i klawiatury |
| S5-T07 | potwierdzony wcześniejszy zwrot w UI | S5-T04, S5-T05 | test natychmiastowej blokady, konfliktu czasu i niedostępnej akcji |

### Gate sprintu

- tylko LIBRARIAN tworzy i wcześniej kończy Loan;
- aktywny duplikat tej samej pary zawsze kończy się 409;
- po RETURNED albo EXPIRED można utworzyć osobny rekord historyczny;
- EXPIRED nie może zostać oznaczony RETURNED;
- pełny przepływ bibliotekarza działa bez ręcznego wywoływania API.

## 11. Sprint 6 — półka czytelnika i pobranie PDF

### Cel sprintu

Dostarczyć READER półkę, historię i chronione pobieranie PDF do końca aktywnego
wypożyczenia.

### Zadania

| ID | Wynik zadania | Zależność | Obowiązkowy dowód |
|---|---|---|---|
| S6-T01 | /me/loans, szczegóły i efektywne filtry z właścicielem z sesji | S5-T07 | test IDOR listy i szczegółu dla dwóch czytelników |
| S6-T02 | półka ACTIVE, historia RETURNED/EXPIRED i znacznik WITHDRAWN | S6-T01 | test pustego stanu, dat, statusów i wycofania |
| S6-T03 | endpoint PDF z ponowną kontrolą właściciela, dueAt i prywatnego storage | S6-T01 | test przed, równo i po dueAt, zwrotu, IDOR i brakującego pliku |
| S6-T04 | pobranie w UI, bezpieczne nagłówki, obsługa konfliktu czasu i komunikat ograniczenia | S6-T02, S6-T03 | test nagłówków, no-store, nosniff i przejścia ACTIVE→EXPIRED |

### Gate sprintu

- cudze i nieistniejące wypożyczenie są dla READER nierozróżnialne;
- ACTIVE pozwala pobrać PDF, a RETURNED i EXPIRED blokują kolejne pobrania;
- WITHDRAWN nie blokuje PDF istniejącego ACTIVE;
- storageKey i token nie występują w URL ani odpowiedzi;
- UI informuje, że wcześniej pobranej kopii nie można odebrać.

## 12. Sprint 7 — release candidate i dowody systemowe

### Cel sprintu

Potwierdzić cały przepływ w czystym środowisku, usunąć wykryte regresje i
przygotować powtarzalny demonstracyjny release candidate bez deklarowania
gotowości produkcyjnej.

### Zadania

| ID | Wynik zadania | Zależność | Obowiązkowy dowód |
|---|---|---|---|
| S7-T01 | E2E rejestracja→ręczne wypożyczenie→pobranie→zwrot→blokada | S6-T04 | deterministyczny przebieg na izolowanej bazie i storage |
| S7-T02 | systemowa regresja bezpieczeństwa i czasu | S7-T01 | IDOR, role, CSRF, reuse, rate limit, dueAt, duplikat i WITHDRAWN |
| S7-T03 | audyt dostępności oraz responsywności krytycznych ekranów | S7-T01 | keyboard-only, fokus, formularze i udokumentowany zakres WCAG |
| S7-T04 | minimalne obrazy runtime, non-root, graceful shutdown, smoke i rozszerzony skan CI | S7-T02 | skan obrazu, start bez sekretów i kontrolowany stop |
| S7-T05 | zweryfikowany runbook, clean-room start, migracje, seed, backup i rollback demonstracyjny | S7-T04 | wykonanie instrukcji od świeżego klonu przez inną osobę lub mentora |

### Gate sprintu

- cały pipeline przechodzi na aktualnej głównej gałęzi;
- główny E2E nie używa sleep do oczekiwania na dueAt;
- obrazy nie zawierają sekretów ani narzędzi developerskich w runtime;
- nowa osoba może odtworzyć środowisko z runbooka;
- status projektu nie sugeruje gotowości produkcyjnej bez dodatkowych dowodów.

## 13. Progresywny quality gate CI

Minimalne CI powstaje w S0-T01. Następne zadania rozszerzają je w tym samym PR,
w którym pojawia się nowy rodzaj kodu lub ryzyka.

| Od zadania | Nowa obowiązkowa kontrola |
|---|---|
| S0-T01 | format, typecheck, lint, unit, build i kontrola diffu |
| S0-T02 | start kontenerów oraz non-root |
| S0-T03 | testy HTTP i health/readiness |
| S0-T04 | PostgreSQL, clean-room migration i seed |
| S1-T04 | rotacja sesji i reuse detection |
| S1-T06 | CSRF, rate limit, audyt auth i secret scan |
| S1-T07 | testy komponentów auth i build React/Vite SPA |
| S2-T02 | prywatny storage i seed plików |
| S2-T05 | testy komponentów katalogu i zachowania query URL |
| S3-T05 | walidacja PDF, traversal i kompensacja storage |
| S5-T02 | test współbieżności PostgreSQL |
| S6-T03 | testy IDOR oraz granicy dueAt dla PDF |
| S7-T01 | główny E2E |
| S7-T04 | build i skan obrazów produkcyjnych |

Dokładne nazwy checków zostaną przypięte razem ze skryptami. Lokalna komenda
zbiorcza i pipeline muszą używać tych samych skryptów źródłowych.

## 14. Definition of Ready zadania

Zadanie może otrzymać READY, gdy:

- ma ID, tytuł, jednego właściciela i jeden rezultat;
- mieści się w jednym możliwym do przeglądu PR-ze;
- wskazuje powiązane wymagania, przypadki użycia i ADR-y;
- zależności są MERGED albo jawnie wskazane;
- kryteria akceptacji i przypadki negatywne są jednoznaczne;
- zależne ADR-y, kontrakty API i model danych zostały przejrzane;
- wskazano najwęższe testy i komendy quality gate'u;
- opisano wpływ na migracje, bezpieczeństwo, dokumentację i rollback;
- zakres poza zadaniem oraz poza MVP jest jawny;
- właściciel rozumie plan przed przekazaniem jego fragmentów AI.

## 15. Definition of Done zadania

Zadanie może otrzymać VERIFIED, gdy:

- kryteria akceptacji mają powtarzalne dowody;
- kod, testy, migracje i dokumentacja tworzą spójny przyrost;
- lokalny gate przeszedł albo brak kroku oznaczono uczciwie NOT_AVAILABLE;
- diff został przejrzany przez właściciela;
- powstał logiczny commit odnoszący się do ID zadania;
- gałąź została wypchnięta po wymaganym potwierdzeniu;
- PR zawiera opis, zakres, testy, ryzyka i rollback;
- CI oraz wymagane review przeszły;
- PR został scalony bez omijania required checks;
- link do PR-u i dowody zostały zapisane przy zadaniu.

## 16. Szablon zadania przed sprintem

~~~text
ID i tytuł:
Sprint:
Status: PLANNED
Właściciel: jedna osoba
Cel i wartość:
Zakres:
Poza zakresem:
Zależności:
Powiązane FR/UC/ADR:
Kryteria akceptacji:
Przypadki negatywne:
Wpływ na API/dane/UI/bezpieczeństwo:
Testy i komendy local gate:
Migracja i rollback:
Dokumentacja/ADR:
Plan commitu:
Plan gałęzi i PR-u:
Dowody po wykonaniu:
~~~

## 17. Macierz ryzyka implementacji

| Ryzyko | Najwcześniejsze zadanie wykrycia | Obowiązkowy dowód |
|---|---|---|
| brak gate'u dla pierwszych PR-ów | S0-T01 | CI uruchomione w bootstrapowym PR |
| mass assignment roli | S1-T02 | test rejestracji |
| publiczny PDF | S2-T02 | test braku bezpośredniego URL |
| niepoprawny status czasu | S4-T04 | test kontrolowanego Clock |
| równoczesny duplikat | S5-T02 | test PostgreSQL concurrency |
| IDOR PDF | S6-T03 | test dwóch czytelników |
| wycofanie kończy dostęp | S6-T03 | regresja ACTIVE+WITHDRAWN |
| niedostępny interfejs | każde zadanie UI, S7-T03 | test komponentu i audyt |
| AI wprowadza niezweryfikowaną zmianę | każde zadanie | self-review diffu i wynik gate'u |
| dokumentacja wyprzedza kod | każde zadanie | aktualny status i link do dowodu |
