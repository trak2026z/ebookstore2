# Runbook — wymagania przedimplementacyjne

## 1. Status

Projekt jest greenfield. Nie istnieją jeszcze obrazy, plik Compose, skrypty,
migracje ani pipeline CI. Z tego powodu dokument nie przedstawia żadnego
polecenia jako działającego.

Runbook stanie się instrukcją wykonawczą dopiero po dodaniu i sprawdzeniu każdej
komendy w czystym środowisku.

## 2. Planowane wymagania hosta

- Git;
- Docker Desktop albo Docker Engine;
- Docker Compose v2;
- wystarczające miejsce na obrazy, bazę i demonstracyjne PDF.

Node.js, npm, Prisma i PostgreSQL nie powinny być wymagane bezpośrednio na
hoście.

## 3. Planowane usługi

| Usługa | Odpowiedzialność | Dowód gotowości |
|---|---|---|
| workspace | instalacja, jakość, migracje i testy | proces non-root |
| postgres | dane relacyjne | healthcheck |
| api | REST API i autoryzowane odpowiedzi PDF | liveness oraz readiness |
| web | SPA | healthcheck HTTP i bezpośrednia trasa |
| storage | prywatny wolumen PDF | kontrolowany zapis i odczyt przez api |

Storage nie jest osobnym publicznym serwerem ani usługą web.

## 4. Konfiguracja i sekrety

Przyszła dokumentacja może wymieniać nazwy zmiennych, ale nigdy ich prawdziwe
wartości. Minimalne grupy:

- połączenie z PostgreSQL;
- klucze podpisu tokenów i CSRF;
- parametry cookie i origin;
- katalog prywatnego storage;
- FIRST_LIBRARIAN_EMAIL;
- FIRST_LIBRARIAN_PASSWORD;
- tryb środowiska i poziom logowania.

Zasady:

- przykładowy plik ma wyłącznie placeholdery;
- sekret bibliotekarza nie pojawia się w logu, historii poleceń ani seedzie;
- brak wymaganej zmiennej zatrzymuje start;
- sekrety nie są kopiowane do obrazu;
- wartości testowe są fikcyjne i odseparowane od developmentu.

## 5. Docelowe scenariusze runbooka

Zweryfikowana wersja ma opisać:

1. zbudowanie środowiska;
2. instalację zależności w kontenerze;
3. uruchomienie PostgreSQL, API i web;
4. kontrolę statusu usług;
5. wdrożenie istniejących migracji;
6. uruchomienie deterministycznego seedu;
7. kontrolę liczby przykładowych publikacji i konta bibliotekarza;
8. uruchomienie najwęższych testów i pełnej bramki;
9. smoke głównego przepływu;
10. diagnostykę bazy, sesji i storage;
11. bezpieczne zatrzymanie;
12. osobno oznaczony destrukcyjny reset danych.

## 6. Migracje

Runbook musi rozróżnić:

- generowanie klienta ORM;
- utworzenie nowej migracji developerskiej;
- wdrożenie istniejących migracji;
- sprawdzenie statusu schematu;
- rollback aplikacji bez automatycznego rollbacku danych;
- odtworzenie bazy z backupu;
- destrukcyjny reset wyłącznie danych demonstracyjnych.

Zwykły start aplikacji nie tworzy ani nie modyfikuje migracji. Reset bazy nie
jest częścią testu jakości ani automatycznego deployu.

## 7. Seed

Seed powinien:

- być idempotentny;
- tworzyć około 20 fikcyjnych publikacji;
- tworzyć autorów, kategorie i bezpieczne PDF fixtures;
- utworzyć pierwszego LIBRARIAN wyłącznie przy dostarczonych sekretach;
- haszować hasło;
- nie wypisywać hasła;
- nie nadpisywać istniejącego konta bez jawnej operacji;
- zapisać wersję danych demonstracyjnych.

Po seedzie smoke sprawdza jedynie oczekiwany stan, nie ujawniając danych
uwierzytelniających.

## 8. Prywatny storage

Runbook ma wskazywać:

- punkt montowania dostępny tylko API;
- właściciela i minimalne uprawnienia katalogu;
- maksymalny rozmiar PDF 25 MiB;
- sposób sprawdzenia gotowości bez publicznego odczytu pliku;
- procedurę diagnozy brakującego pliku bez wypisywania pełnej ścieżki;
- backup zgodny z backupem metadanych bazy;
- spójny sposób odtwarzania bazy i plików.

Nie wolno:

- montować storage do web jako publiczny katalog;
- używać nazwy przesłanej przez klienta jako ścieżki;
- publikować storageKey;
- usuwać całego wolumenu w zwykłym troubleshooting.

## 9. Minimalne smoke testy

### Tożsamość

- rejestracja tworzy READER;
- próba przesłania LIBRARIAN jest odrzucana;
- login, refresh i logout;
- odrzucenie starej sesji;
- READER nie otwiera tras LIBRARIAN.

### Katalog

- publicznie widoczne jest tylko PUBLISHED;
- katalog jest stronicowany;
- DRAFT i WITHDRAWN zwracają 404;
- PDF nie ma publicznego URL;
- około 20 pozycji demonstracyjnych jest dostępnych po seedzie.

### Wypożyczenia

- bibliotekarz znajduje czytelnika;
- poprawne daty tworzą ACTIVE;
- przyszły start i nieprzyszły dueAt są odrzucane;
- aktywny duplikat daje 409;
- RETURNED i EXPIRED pozwalają na nowe historyczne wypożyczenie;
- wcześniejszy zwrot blokuje pobranie;
- dueAt blokuje pobranie bez crona;
- EXPIRED nie może przejść do RETURNED;
- wycofanie nie kończy ACTIVE.

### Własność i PDF

- właściciel pobiera PDF dla ACTIVE;
- inny czytelnik otrzymuje bezpieczne 404;
- RETURNED i EXPIRED otrzymują LOAN_NOT_ACTIVE;
- WITHDRAWN z ACTIVE nadal działa;
- brak fizycznego pliku nie ujawnia storageKey ani ścieżki;
- odpowiedź ma bezpieczne nagłówki.

### Frontend

- bezpośrednie trasy SPA;
- odtworzenie sesji;
- katalog bez przycisku Wypożycz;
- aktywna półka i historia;
- znacznik publikacji wycofanej;
- formularz ręcznego wypożyczenia;
- keyboard-only głównego przepływu.

## 10. Planowana bramka jakości

Po utworzeniu skryptów runbook wskaże dokładne istniejące komendy dla:

1. walidacji konfiguracji;
2. format check;
3. typecheck strict;
4. lint;
5. testów jednostkowych;
6. testów HTTP i PostgreSQL;
7. build;
8. migracji na pustej bazie;
9. smoke API i web;
10. E2E;
11. skanu sekretów, zależności i obrazów;
12. kontroli diffu.

Nie wolno wpisywać oczekiwanej liczby testów ani wyniku audytu bez
powtarzalnego źródła.

## 11. Diagnostyka

### API nie jest ready

Sprawdzić bez ujawniania sekretów:

- stan PostgreSQL;
- status migracji;
- dostępność katalogu storage;
- uprawnienia procesu;
- requestId błędu.

### PDF zwraca FILE_UNAVAILABLE

Sprawdzić:

- czy metadane PublicationPdf istnieją;
- czy plik istnieje w dozwolonym storage;
- czy checksum i rozmiar odpowiadają metadanym;
- czy proces ma uprawnienie odczytu;
- czy log nie ujawnia ścieżki.

Nie należy obchodzić kontroli przez przeniesienie pliku do publicznego katalogu.

### Wypożyczenie wygląda na ACTIVE w bazie, ale API zwraca EXPIRED

To oczekiwane zachowanie. storedStatus pozostaje ACTIVE, a status efektywny
wynika z dueAt. Nie należy ręcznie aktualizować rekordu ani uruchamiać procesu
wygaszającego.

### Nie można utworzyć nowego wypożyczenia

Sprawdzić:

- rolę czytelnika;
- status publikacji i obecność PDF;
- relacje dat względem tej samej chwili now;
- istniejący stored ACTIVE z dueAt > now;
- błąd serializacji i wynik ograniczonego retry.

## 12. Zatrzymanie i reset

Runbook rozdziela:

- zatrzymanie procesów bez usuwania danych;
- ponowne uruchomienie;
- usunięcie kontenerów bez wolumenów;
- destrukcyjne usunięcie bazy i storage.

Destrukcyjny reset musi:

- wymagać jawnego potwierdzenia;
- wskazać dokładne środowisko i wolumeny;
- opisać utratę wypożyczeń, kont i PDF;
- być zabroniony dla danych realnych bez zatwierdzonego backupu.

## 13. Backup i odtworzenie

Przed realnym wdrożeniem wymagany jest przetestowany proces:

1. spójnego backupu PostgreSQL i storage;
2. szyfrowania i ograniczenia dostępu;
3. retencji;
4. odtworzenia do osobnego środowiska;
5. sprawdzenia powiązania PublicationPdf ze storage;
6. udokumentowanego RPO i RTO.

MVP demonstracyjne nie deklaruje produkcyjnego RPO ani RTO.

## 14. Kryterium publikacji komendy

Komenda może wejść do runbooka dopiero, gdy:

- odpowiada istniejącemu skryptowi lub konfiguracji;
- została wykonana od świeżego klonu repozytorium;
- ma opis środowiska i oczekiwanego wyniku;
- nie ujawnia sekretu;
- jest bezpieczna przy ponowieniu albo ma jawny rollback;
- operacja destrukcyjna ma ostrzeżenie i dokładny zakres.

## 15. Uzupełnienie po implementacji

Każde zadanie tworzące konfigurację, migrację, usługę albo skrypt aktualizuje ten
runbook w tym samym PR-ze i dołącza powtarzalny dowód. Nie odkłada się runbooka
do końcowego sprintu. Końcową instrukcję sprawdza osoba, która nie przygotowywała
środowiska.

## 16. S0-T01 — bootstrap i lokalna bramka jakości

### Wymagane środowisko

- Node.js 24 LTS;
- npm 11;
- dokładnie jeden root `package-lock.json`.

Do chwili realizacji S0-T02 lokalny gate wymaga Node.js na hoście. Nie należy przedstawiać
tego jako docelowego procesu Docker-first.

### Instalacja deterministyczna

Po pierwszym zastosowaniu plików S0-T01:

```bash
npm install --package-lock-only --ignore-scripts
git diff -- package-lock.json
npm ci
```

Pierwsza komenda tworzy lockfile bez wykonywania skryptów lifecycle zależności. Właściciel
zadania przegląda lockfile przed `npm ci`.

### Lokalny gate

```bash
npm run quality
```

Kolejność jest współdzielona z CI:

1. `npm run validate:repo`;
2. `npm run format:check`;
3. `npm run typecheck`;
4. `npm run lint`;
5. `npm run test:ci`;
6. `npm run build`.

### Diagnostyka

- brak lub więcej niż jeden lockfile: uruchomić `npm run validate:repo` i usunąć obcy
  lockfile zamiast omijać kontrolę;
- niewłaściwy Node.js: użyć `.nvmrc` albo `.node-version`;
- błąd formatowania: `npm run format`, następnie przejrzeć diff;
- błąd testu: uruchomić `npm test -- --reporter=verbose`;
- błąd tylko w CI: potwierdzić Node.js 24, `npm ci` i identyczne `npm run quality`.

### Artefakty

Workflow `qgp` publikuje katalog `coverage/` przez 14 dni. Nie publikuje bazy, danych
użytkowników ani sekretów.

### Rollback

Wycofać commit S0-T01 poleceniem:

```bash
git revert <merge_sha>
```

Nie wyłączać błędnego required checku w celu scalenia PR-u. Najpierw naprawić workflow albo
jawnie udokumentować awarię infrastruktury CI.

## 17. S0-T02 — środowisko kontenerowe

### Wymagania hosta

- Git;
- Docker Desktop albo Docker Engine;
- Docker Compose v2.

Node.js, npm i PostgreSQL nie są wymagane na hoście.

### Pierwsze uruchomienie

```bash
./scripts/dev.sh lock
git diff -- package-lock.json
./scripts/dev.sh up
```

`lock` generuje jeden root `package-lock.json` w przypiętym obrazie Node.js.
`up` buduje obraz, inicjalizuje wolumeny, uruchamia PostgreSQL i workspace,
wykonuje `npm ci` oraz sprawdza UID procesów.

### Bramka jakości

```bash
./scripts/dev.sh quality
```

Pełny gate działa w kontenerze workspace. CI używa tego samego skryptu przez
`./scripts/dev.sh ci`.

### Stan i diagnostyka

```bash
./scripts/dev.sh status
./scripts/dev.sh verify
./scripts/dev.sh logs
./scripts/dev.sh logs postgres
./scripts/dev.sh shell
```

PostgreSQL nie publikuje portu na hosta. Narzędzia bazodanowe uruchamia się
wewnątrz sieci Compose.

### Dane i artefakty

Źródła są bind-mountem, natomiast zależności, cache npm, build, coverage, raporty
i dane PostgreSQL znajdują się w nazwanych wolumenach Dockera. Projekt nie tworzy
lokalnych katalogów `node_modules`, `dist`, `coverage`, `reports` ani katalogu
danych bazy.

Obrazy i wolumeny nadal zużywają przestrzeń zarządzaną przez Docker Desktop lub
Docker Engine.

### Zatrzymanie

```bash
./scripts/dev.sh down
```

Polecenie zachowuje named volumes.

### Destrukcyjny reset projektu

```bash
RESET_VOLUMES=YES ./scripts/dev.sh reset
```

Reset usuwa wyłącznie zasoby projektu Compose `ebookstore2`. Nie używa globalnego
`docker system prune`.

### Bezpieczeństwo

- workspace działa jako użytkownik `node`;
- długotrwały proces PostgreSQL działa jako użytkownik nie-root;
- workspace ma `read_only`, `no-new-privileges` i `cap_drop: ALL`;
- PostgreSQL ma read-only root filesystem oraz tmpfs dla katalogów runtime;
- baza nie ma portu opublikowanego na hosta;
- `.env.example` zawiera wyłącznie wartości przykładowe;
- prawdziwe sekrety pozostają w ignorowanym `.env`.
