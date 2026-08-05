# Sprint 0 — fundament i egzekwowalna jakość eBiblioteki

**Status:** PLANNED  
**Charakter sprintu:** sprint dydaktyczny domykany zakresem i dowodami, bez stałego timeboxu  
**Cel nadrzędny:** uruchomić minimalne monorepo, API i PostgreSQL oraz wdrożyć CI zdolne oceniać każdy kolejny Pull Request.

## 1. Podstawa projektu

Sprint 0 wynika bezpośrednio z:

- `docs/08-plan-implementacji.md`, sekcja „Sprint 0 — fundament i egzekwowalna jakość”;
- `docs/adr/0020-learning-sprints-and-task-gates.md`, definiującego jedno zadanie jako jeden możliwy do przeglądu PR;
- `docs/adr/0010-ci-strategy.md`, wymagającego minimalnego CI już w pierwszym zadaniu;
- `docs/adr/0001-monorepo.md`, `0003-backend-framework.md`, `0004-database-and-orm.md`, `0008-testing-strategy.md` i `0009-containerization.md`;
- wymagań NFR z `docs/03-wymagania-i-backlog.md`;
- architektury i granic wdrożenia z `docs/05-architektura.md`.

Dokumentacja opisuje projekt greenfield. Kod, migracje, testy i środowiska jeszcze nie istnieją. Sprint 0 nie może więc zakładać istniejącego repozytorium aplikacji ani zielonego pipeline’u.

## 2. Cel sprintu i demonstracja

### Cel sprintu

Po zakończeniu Sprintu 0 zespół ma dysponować powtarzalnym środowiskiem developerskim, minimalnym szkieletem API i bazy oraz procesem jakości, który chroni główną gałąź od pierwszych przyrostów funkcjonalnych.

### Scenariusz demonstracyjny

Na czystym hoście z Git, Dockerem i Docker Compose, bez lokalnego Node.js i PostgreSQL:

1. sklonować repozytorium;
2. uruchomić środowisko kontenerowe;
3. wykonać migracje od pustej bazy;
4. uruchomić idempotentny seed dwukrotnie;
5. potwierdzić, że procesy działają jako non-root;
6. wywołać liveness oraz readiness;
7. zatrzymać PostgreSQL i wykazać, że liveness nadal działa, a readiness zwraca kontrolowany błąd;
8. otworzyć testowy PR i wykazać automatyczne wykonanie formatowania, typechecku, lintowania, testów i buildu;
9. wykazać, że nieudany required check blokuje merge.

## 3. Zakres

### W zakresie

- npm workspaces i jeden root lockfile;
- TypeScript strict oraz wspólne konfiguracje;
- formatter, lint, Vitest i skrypty jakości;
- szablon Pull Requestu, konwencje branch/commit/PR i ochrona głównej gałęzi;
- minimalny workflow CI uruchamiany dla PR i głównej gałęzi;
- developerskie kontenery `workspace` i `postgres`, później `api`;
- procesy non-root, healthchecki i konfiguracja oparta na zmiennych środowiskowych;
- minimalne NestJS REST API z prefiksem `/api/v1`;
- requestId, wspólny model błędu, walidacja allowlist, redakcja logów i wstrzykiwany `Clock`;
- oddzielne liveness `/health` i readiness `/ready`;
- Prisma, pierwsza migracja, wzorzec repozytorium i idempotentny szkielet seedu;
- clean-room verification od pustej bazy;
- dokumentacja uruchomienia, diagnostyki i rollbacku.

### Poza zakresem

- logowanie, rejestracja, sesje i role;
- funkcjonalny frontend React/Vite;
- modele domenowe katalogu, publikacji, czytelników i wypożyczeń;
- storage PDF;
- produkcyjne obrazy, TLS, backup, monitoring i deployment;
- pełny E2E biznesowy;
- deklarowanie gotowości produkcyjnej.

Frontend jest planowany w `apps/web`, ale funkcjonalna aplikacja SPA powstaje dopiero w S1-T07. Sprint 0 nie powinien implementować ekranów ani routingu użytkowego.

## 4. Docelowy stan architektoniczny po Sprincie 0

```text
przeglądarka / klient HTTP
        |
        | /api/v1
        v
NestJS API
  |-- request context: requestId + jedna chwila now
  |-- validation: whitelist + reject unknown fields
  |-- error filter: stabilny envelope błędu
  |-- logger: strukturalny i redagowany
  |-- /health: stan procesu, bez zależności od DB
  |-- /ready: stan PostgreSQL
        |
        v
Prisma repository boundary
        |
        v
PostgreSQL
```

W Sprint 0 readiness sprawdza PostgreSQL. Kontrola prywatnego storage pozostaje `NOT_AVAILABLE` do chwili wprowadzenia adaptera storage w późniejszym sprincie. Nie wolno oznaczać jej jako `PASSED`.

## 5. Backlog Sprintu 0

Każde zadanie ma jednego ludzkiego właściciela, jeden wynik i jeden PR. Pole „Właściciel” musi zostać uzupełnione przed zmianą statusu na READY.

---

## S0-T01 — Bootstrap monorepo i minimalnego CI

**Właściciel:** TBD  
**Zależności:** brak  
**Proponowana gałąź:** `task/s0-t01-bootstrap-quality`  
**Tytuł PR:** `[S0-T01] Bootstrap monorepo and quality gates`

### Cel

Utworzyć deterministyczny fundament repozytorium i minimalny gate jakości, który działa lokalnie oraz w PR.

### Zakres

- root `package.json` z npm workspaces;
- dokładnie jeden `package-lock.json`;
- wspólne konfiguracje TypeScript strict, ESLint i formattera;
- Vitest oraz skrypty root uruchamiające kontrole workspace’ów;
- pakiety bazowe: `contracts`, `tsconfig`, `eslint-config`, `test-utils`;
- minimalny współdzielony kontrakt błędu zgodny z ADR-0014, aby test runner miał rzeczywisty, a nie pozorny przypadek testowy;
- `.editorconfig`, `.gitignore`, plik wersji runtime albo pole `engines`;
- szablon PR i instrukcja pracy z zadaniem;
- workflow CI z minimalnymi uprawnieniami, deterministycznym `npm ci`, concurrency i anulowaniem starszych przebiegów;
- konfiguracja branch protection po pierwszym zielonym przebiegu.

### Kryteria akceptacji

1. `npm ci` używa jednego lockfile i nie modyfikuje go w CI.
2. TypeScript działa w trybie `strict`; planowane są także `noUncheckedIndexedAccess` i `exactOptionalPropertyTypes`.
3. Istnieją skrypty źródłowe dla format check, typecheck, lint, unit i build.
4. Jedna komenda zbiorcza uruchamia lokalny gate w tej samej kolejności co CI.
5. PR automatycznie uruchamia pipeline.
6. Workflow używa domyślnie `contents: read` i nie wymaga sekretów.
7. Szablon PR zawiera: cel, zakres, poza zakresem, testy, ryzyka, migrację, rollback i checklistę.
8. Co najmniej jeden rzeczywisty test weryfikuje wspólny kontrakt, zamiast używać pustego `passWithNoTests`.
9. W dokumentacji zapisano nazwy required checks i sposób ich ustawienia.
10. Nie ma bezpośredniego pushu do głównej gałęzi po aktywowaniu ochrony.

### Przypadki negatywne

- drugi lockfile powoduje błąd walidacji repo;
- błąd typechecku lub testu kończy workflow statusem failed;
- sekretopodobna wartość nie trafia do przykładowej konfiguracji ani logu;
- brak testów nie jest maskowany jako pełne pokrycie.

### Dowody

- lokalny log pełnego gate’u;
- link do CI uruchomionego w bootstrapowym PR;
- screenshot lub zapis ustawień required checks;
- link do merged PR i commit merge.

### Rollback

Revert PR-u S0-T01. Ochronę głównej gałęzi można tymczasowo zdjąć wyłącznie jako udokumentowaną operację administracyjną; błędnego required checku nie wolno omijać przez merge administracyjny.

---

## S0-T02 — Developerskie kontenery workspace i PostgreSQL

**Właściciel:** TBD  
**Zależności:** S0-T01 MERGED  
**Proponowana gałąź:** `task/s0-t02-dev-containers`  
**Tytuł PR:** `[S0-T02] Add containerized development baseline`

### Cel

Zapewnić clean start bez lokalnego Node.js i PostgreSQL oraz uruchamiać narzędzia jakości w kontenerze non-root.

### Zakres

- developerski Dockerfile dla workspace z przypiętą wersją Node wybraną po weryfikacji zgodności;
- Docker Compose z usługami `workspace` i `postgres`;
- wolumen zależności workspace i wolumen danych PostgreSQL;
- healthcheck PostgreSQL;
- użytkownik non-root w workspace;
- `no-new-privileges`, ograniczenie capabilities tam, gdzie jest wykonalne;
- `.dockerignore`;
- `.env.example` zawierający wyłącznie placeholdery;
- komendy start/stop/log/reset w runbooku;
- CI rozszerzone o build/start kontenerów i test UID procesu.

### Kryteria akceptacji

1. Host wymaga wyłącznie Git, Docker i Docker Compose v2.
2. `docker compose build` kończy się poprawnie od czystego cache.
3. `docker compose up -d postgres` prowadzi do stanu healthy.
4. `docker compose run --rm workspace ...` uruchamia pełny lokalny gate.
5. `id -u` w workspace nie zwraca `0`.
6. Źródła są montowane tylko w development.
7. Brak wymaganej konfiguracji prowadzi do kontrolowanego błędu, gdy pojawi się konsument danej zmiennej.
8. Przykładowa konfiguracja nie zawiera prawdziwego hasła, tokenu ani danych osobowych.
9. Reset danych jest osobną, jawnie destrukcyjną komendą.
10. CI potwierdza start kontenerów i non-root.

### Przypadki negatywne

- uruchomienie bez wymaganego placeholdera nie może cicho użyć wartości produkcyjnej;
- workspace nie może działać jako root;
- port PostgreSQL nie jest traktowany jako publiczny interfejs produkcyjny;
- prywatny storage nie jest montowany do przyszłej usługi web.

### Dowody

- `docker compose config`;
- `docker compose ps`;
- wynik healthchecku PostgreSQL;
- `docker compose run --rm workspace id`;
- clean start po `docker compose down -v`;
- link do CI rozszerzonego w tym samym PR.

### Rollback

Revert PR-u. Dane development można usunąć przez jawne `docker compose down -v`; ta operacja nie jest procedurą dla środowiska z realnymi danymi.

---

## S0-T03 — Fundament NestJS API i obserwowalność

**Właściciel:** TBD  
**Zależności:** S0-T02 MERGED  
**Proponowana gałąź:** `task/s0-t03-api-foundation`  
**Tytuł PR:** `[S0-T03] Add API foundation and health endpoints`

### Cel

Uruchomić minimalne NestJS API z bezpiecznymi kontraktami technicznymi, zanim pojawi się logika biznesowa.

### Zakres

- `apps/api` z NestJS i adapterem Express;
- globalny prefiks `/api/v1`;
- walidowana konfiguracja;
- request context z `requestId` i jedną chwilą `now` na żądanie;
- interfejs `Clock`, implementacja systemowa i testowa;
- globalna walidacja allowlist oraz odrzucanie nieznanych pól;
- globalny filtr błędów zgodny z kontraktem `code`, `message`, `requestId`, `details`;
- strukturalny logger z redakcją haseł, tokenów, cookie i kluczy storage;
- `/api/v1/health` jako liveness niezależne od bazy;
- `/api/v1/ready` jako readiness PostgreSQL;
- graceful shutdown;
- usługa `api` w Compose;
- testy HTTP z bazą dostępną i niedostępną;
- CI rozszerzone o testy HTTP i health/readiness.

### Decyzja przejściowa dla readiness

Prisma pojawia się dopiero w S0-T04. W S0-T03 readiness może korzystać z małego portu `DependencyProbe` i implementacji TCP dla PostgreSQL opartej na standardowym API Node.js. S0-T04 zastępuje ją probe’em wykonującym kontrolowane zapytanie przez Prisma. Dzięki temu zadanie nie wprowadza tymczasowej biblioteki bazodanowej.

### Kryteria akceptacji

1. `GET /api/v1/health` zwraca 200, stabilny JSON i requestId bez odpytywania bazy.
2. `GET /api/v1/ready` zwraca 200 przy dostępnej bazie.
3. Po zatrzymaniu PostgreSQL `/health` nadal zwraca 200, a `/ready` zwraca 503 `DEPENDENCY_UNAVAILABLE`.
4. Każda kontrolowana odpowiedź błędna zawiera `code`, `message`, `requestId` i `details`.
5. Odpowiedź 5xx nie ujawnia stack trace, ścieżki, wyjątku frameworka ani konfiguracji.
6. Nieznane pola wejściowe są odrzucane.
7. requestId jest widoczny w odpowiedzi, błędzie i logu.
8. Logger redaguje pola wrażliwe; test nie porównuje realnych sekretów.
9. `Clock` daje jedną chwilę na całe żądanie i może być zastąpiony w teście.
10. Proces obsługuje sygnał zakończenia w sposób kontrolowany.
11. CI uruchamia testy HTTP w środowisku z PostgreSQL.

### Przypadki negatywne

- baza niedostępna nie może zmienić liveness na failed;
- wyjątek nie może ujawnić stack trace klientowi;
- klient nie może wymusić własnego requestId bez walidacji przyjętej polityki;
- logger nie może zapisać `authorization`, `cookie`, `password`, `token` ani przyszłego `storageKey`;
- readiness nie może zapisywać danych.

### Dowody

- testy Supertest dla health/readiness;
- test redakcji loggera;
- test globalnego filtra błędów;
- log smoke z requestId;
- wynik `docker compose stop postgres` i ponownych wywołań endpointów;
- link do rozszerzonego CI.

### Rollback

Revert PR-u. Ponieważ zadanie nie tworzy danych domenowych ani migracji, rollback nie wymaga operacji na danych.

---

## S0-T04 — Prisma, pierwsza migracja i idempotentny seed

**Właściciel:** TBD  
**Zależności:** S0-T03 MERGED  
**Proponowana gałąź:** `task/s0-t04-prisma-bootstrap`  
**Tytuł PR:** `[S0-T04] Add Prisma bootstrap migration and seed`

### Cel

Wprowadzić kontrolowany dostęp do PostgreSQL, wersjonowane migracje i powtarzalny mechanizm seedu od pustej bazy.

### Zakres

- Prisma i adapter PostgreSQL z wersjami przypiętymi po sprawdzeniu zgodności;
- `schema.prisma` bez przedwczesnego modelowania User, Session, Publication i Loan;
- pierwsza migracja;
- port repozytorium oraz implementacja Prisma;
- szkielet idempotentnego seedu;
- zamiana przejściowego readiness probe na kontrolowane zapytanie przez Prisma;
- komendy migrate, seed i clean-room verification uruchamiane w kontenerze;
- CI rozszerzone o PostgreSQL integration, migrację od pustej bazy i dwukrotne wykonanie seedu.

### Proponowana decyzja do zatwierdzenia w refinementcie

Pierwsza migracja może utworzyć wyłącznie `SystemMetadata`, opisane w `docs/06-model-danych.md` jako opcjonalny mechanizm identyfikacji wersji deterministycznego seedu. Jest to najmniejsza tabela wspierająca realny, idempotentny seed bez wyprzedzania modeli domenowych Sprintu 1 i 2.

Jeżeli zespół odrzuci `SystemMetadata`, karta zadania musi jawnie wskazać inny użyteczny artefakt pierwszej migracji. Nie należy tworzyć sztucznej tabeli tylko po to, aby pipeline był zielony.

### Kryteria akceptacji

1. Migracje są wersjonowane i uruchamiane osobnym kontrolowanym krokiem.
2. Pusta baza przechodzi pełny zestaw migracji bez ręcznej ingerencji.
3. Seed może zostać uruchomiony dwa razy bez duplikatów i bez zmiany istniejącego sekretu.
4. Seed używa wyłącznie fikcyjnych danych; w S0 nie tworzy jeszcze domenowych użytkowników ani publikacji.
5. Readiness wykonuje kontrolowane sprawdzenie PostgreSQL przez Prisma.
6. Warstwa HTTP nie importuje modeli Prisma.
7. Dostęp do bazy jest schowany za portem repozytorium.
8. Błąd migracji lub seedu kończy pipeline statusem failed.
9. CI tworzy czystą bazę, uruchamia migracje, seed dwukrotnie i test połączenia.
10. Runbook rozróżnia migrację, seed i destrukcyjny reset.

### Przypadki negatywne

- ponowny seed nie tworzy drugiego rekordu tej samej wersji;
- brak `DATABASE_URL` zatrzymuje proces kontrolowanym błędem;
- API nie zwraca wyjątku Prisma klientowi;
- pipeline nie korzysta ze współdzielonej, ręcznie przygotowanej bazy;
- rollback migracji nie usuwa danych bez jawnego potwierdzenia skutku.

### Dowody

- log clean-room migration;
- log dwóch kolejnych uruchomień seedu;
- test repozytorium na realnym PostgreSQL;
- test readiness przez Prisma;
- dokumentacja rollbacku;
- link do CI i merged PR.

### Rollback

W development: jawny reset wolumenu i ponowne wykonanie migracji. W środowisku z danymi: preferowana jest migracja naprawcza do przodu albo kontrolowany revert aplikacji; automatyczne kasowanie historii jest zabronione.

## 6. Kolejność i możliwość pracy równoległej

Zależności są liniowe:

```text
S0-T01 → S0-T02 → S0-T03 → S0-T04
```

Nie zaleca się stacked PR-ów. Każde kolejne zadanie powinno rozpocząć się z aktualnej głównej gałęzi po merge poprzednika. Równolegle można przygotowywać dokumentację lub refinement następnego zadania, ale nie implementację zależną od niescalonego fundamentu.

## 7. Progresywny Quality Gate Pipeline

| Etap | Format | Typecheck | Lint | Unit | Build | Containers | HTTP | PostgreSQL | Migration/seed |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| po S0-T01 | required | required | required | required | required | N/A | N/A | N/A | N/A |
| po S0-T02 | required | required | required | required | required | required | N/A | health only | N/A |
| po S0-T03 | required | required | required | required | required | required | required | readiness | N/A |
| po S0-T04 | required | required | required | required | required | required | required | required | required |

`N/A` oznacza `NOT_AVAILABLE` z uzasadnieniem, nie `PASSED`.

### Zalecana lokalna kolejność gate’u

1. walidacja konfiguracji repo;
2. format check;
3. typecheck strict;
4. lint;
5. testy jednostkowe;
6. testy HTTP i PostgreSQL, gdy są już dostępne;
7. build;
8. build i start kontenerów;
9. clean-room migration i seed, gdy są już dostępne;
10. kontrola diffu i skan sekretów w zakresie dostępnych narzędzi.

Dokładne nazwy skryptów i workflow są decyzją S0-T01. Lokalny gate i CI muszą wywoływać te same skrypty źródłowe.

## 8. Definition of Ready dla zadań Sprintu 0

Zadanie może przejść do READY, gdy:

- ma ID, tytuł, jednego właściciela i jeden mierzalny rezultat;
- mieści się w jednym możliwym do review PR-ze;
- zależność poprzedniego zadania jest MERGED;
- wskazano właściwe ADR-y i NFR-y;
- kryteria akceptacji oraz przypadki negatywne są jednoznaczne;
- ustalono testy i komendy local gate;
- opisano wpływ na konfigurację, bezpieczeństwo, migracje i rollback;
- zakres poza zadaniem jest zapisany;
- właściciel przejrzał plan przed użyciem AI.

## 9. Definition of Done dla zadań Sprintu 0

Zadanie może otrzymać VERIFIED, gdy:

- wszystkie kryteria akceptacji mają powtarzalny dowód;
- kod, testy i dokumentacja tworzą spójny przyrost;
- pełny dostępny local gate przeszedł;
- brakujące kroki są oznaczone `NOT_AVAILABLE`, nie `PASSED`;
- właściciel przejrzał pełny diff;
- istnieje logiczny commit z ID zadania;
- gałąź została wypchnięta i otwarto PR;
- CI oraz wymagane review przeszły;
- PR został scalony bez omijania required checks;
- przy zadaniu zapisano link do PR-u, commit merge, ryzyka, rollback i dowody.

## 10. Gate Sprintu 0

Sprint 0 jest zakończony dopiero wtedy, gdy:

1. S0-T01–S0-T04 są MERGED i VERIFIED.
2. Główna gałąź przechodzi pełny aktualnie dostępny pipeline.
3. Nowy PR automatycznie uruchamia format, typecheck, lint, test i build.
4. Required checks blokują merge.
5. Główna gałąź nie przyjmuje bezpośrednich pushy.
6. Host nie wymaga lokalnego Node.js ani PostgreSQL.
7. Workspace i API działają jako non-root.
8. `/api/v1/health` działa niezależnie od PostgreSQL.
9. `/api/v1/ready` odróżnia dostępność PostgreSQL.
10. Migracje uruchamiają się od pustej bazy.
11. Seed jest idempotentny i przechodzi dwukrotnie.
12. Dokumentacja oraz ADR-y opisują stan faktyczny.
13. Przeprowadzono demonstrację z sekcji 2 i zapisano dowody.
14. Odkryte regresje lub dług techniczny mają osobne zadania backlogu.

## 11. Proponowana struktura repozytorium po Sprincie 0

```text
.github/
  workflows/
    qgp.yml
  pull_request_template.md
apps/
  api/
    src/
    test/
    prisma/
    package.json
packages/
  contracts/
  eslint-config/
  test-utils/
  tsconfig/
docker/
  workspace.Dockerfile
docs/
scripts/
  validate-repo.*
  quality-gate.*
compose.yaml
.env.example
.editorconfig
.gitignore
.dockerignore
package.json
package-lock.json
README.md
```

Nazwy plików są propozycją projektową. Powinny zostać zatwierdzone w S0-T01 i od tego momentu traktowane jako kontrakt repozytorium.

## 12. Konwencje Git i PR

| Element | Konwencja |
|---|---|
| Gałąź | `task/s0-tNN-krotki-slug` |
| Commit | `S0-TNN: imperative summary` |
| PR | `[S0-TNN] Result-oriented title` |
| Merge | po green CI i review; bez direct push |
| Jeden PR | jeden rezultat zadania |
| Dowody | link do CI, log local gate, smoke, rollback |
| AI | wsparcie; właściciel odpowiada za diff i wynik |

Opis PR powinien zawierać: problem/cel, zakres, poza zakresem, kryteria akceptacji, testy, bezpieczeństwo, migrację, rollback, ryzyka i checklistę QGP.

## 13. Ryzyka Sprintu 0

| Ryzyko | Skutek | Ograniczenie |
|---|---|---|
| Pipeline różni się od lokalnego gate’u | „u mnie działa”, niestabilne PR-y | wspólne skrypty źródłowe |
| Pusty lub pozorny test runner | fałszywe poczucie jakości | rzeczywisty test kontraktu w S0-T01 |
| Więcej niż jeden lockfile | niedeterministyczne instalacje | walidacja repo i jeden npm lockfile |
| Kontenery jako root | niebezpieczny wzorzec bazowy | test UID i security options |
| Readiness mylone z liveness | błędna diagnostyka | niezależne endpointy i test awarii DB |
| Tymczasowy klient DB zostaje na stałe | dług techniczny | port probe i zastąpienie przez Prisma w S0-T04 |
| Pierwsza migracja wyprzedza domenę | utrwalenie złego modelu | tylko `SystemMetadata` po zatwierdzeniu albo inny jawny bootstrap |
| Seed przechowuje sekret | wyciek danych | placeholdery, env, test redakcji i secret scan |
| Required check blokuje repo przez błąd konfiguracji | pokusa ominięcia gate’u | naprawa workflow w osobnym PR; brak admin merge |
| Zbyt duży PR | trudny review i rollback | jeden wynik, jeden PR, refinement przed rozpoczęciem |

## 14. Artefakty końcowe Sprintu 0

- cztery merged PR-y powiązane z S0-T01–S0-T04;
- chroniona główna gałąź i lista required checks;
- działający workflow QGP;
- root lockfile i wspólne konfiguracje;
- Compose, Dockerfile workspace i dokumentacja clean start;
- minimalne API z health/readiness;
- testy requestId, błędów, redakcji i awarii DB;
- Prisma schema, pierwsza migracja i seed;
- log clean-room verification;
- zaktualizowany runbook;
- rejestr ryzyk i zadania follow-up.

## 15. Context Frame po zaprojektowaniu

```text
goal: fundament monorepo + API + PostgreSQL + egzekwowalne CI
AC: gate Sprintu 0 z sekcji 10
env: greenfield; host Git + Docker + Compose; Node/DB tylko w kontenerach
files_changed[]: []
pending_tests[]: wszystkie — implementacja jeszcze nie rozpoczęta
last_sha: brak
next_steps: refinement i implementacja wyłącznie S0-T01
```
