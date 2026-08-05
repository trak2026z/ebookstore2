# Architektura eBiblioteki

Dokument opisuje architekturę docelową MVP. Żaden moduł, kontener ani mechanizm
nie jest jeszcze zaimplementowany.

## 1. Styl i granice systemu

eBiblioteka jest modularnym monolitem z aplikacją SPA, REST API, relacyjną bazą
danych i prywatnym storage plików.

~~~text
przeglądarka
  |
  | HTTPS / same-origin
  v
React + Vite SPA
  |
  | /api/v1
  v
NestJS REST API
  |                 |
  | Prisma          | adapter storage
  v                 v
PostgreSQL       prywatne PDF
~~~

W MVP nie ma mikroserwisów, kolejki komunikatów, crona, workera ani zewnętrznego
dostawcy plików.

## 2. Zasady architektoniczne

- backend jest źródłem prawdy dla roli, dat, statusu i dostępu;
- jedna funkcja domenowa ustala efektywny status;
- wszystkie porównania czasu w jednej operacji używają tej samej chwili now;
- historia wypożyczeń jest zachowywana;
- publiczny katalog i prywatny dostęp do PDF mają osobne polityki;
- kontrolery nie zawierają logiki biznesowej;
- modele ORM nie opuszczają warstwy backendu;
- błędy nie ujawniają implementacji;
- zmiany danych krytycznych są transakcyjne i audytowane;
- brak procesu w tle jest świadomą decyzją, nie luką implementacyjną.

## 3. Planowane monorepo

~~~text
apps/
  api/
  web/
packages/
  contracts/
  eslint-config/
  test-utils/
  tsconfig/
docker/
scripts/
storage/
docs/
~~~

Repozytorium używa npm workspaces, jednego lockfile i wspólnych bramek jakości.
Dokładne wspierane wersje narzędzi zostaną przypięte podczas inicjalizacji.

## 4. Moduły backendu

### Moduły infrastrukturalne

- ConfigModule — walidowana konfiguracja;
- DatabaseModule — klient ORM i transakcje;
- HealthModule — liveness;
- ReadinessModule — baza i storage;
- RequestContextModule — requestId i jedna chwila żądania;
- AuditModule — minimalne zdarzenia audytowe;
- StorageModule — prywatny adapter plików;
- ErrorModule — wspólny model błędów.

### Moduły tożsamości

- AuthModule — rejestracja, login, refresh, logout i profil;
- SessionsModule — rotacja oraz unieważnienie;
- AuthorizationModule — role READER i LIBRARIAN.

### Moduły domenowe

- CatalogModule — publiczny katalog;
- LibrarianCatalogModule — autorzy, kategorie, publikacje i PDF;
- ReadersReadModule — odczytowe dane czytelników;
- LoansModule — tworzenie, listy, szczegóły, status i zwrot;
- MyLoansModule — własna półka i historia;
- PdfAccessModule — kontrola i wydawanie pliku.

Nie istnieją moduły Cart, Orders, Payments, Reservations ani LicenseInventory.

## 5. Warstwy backendu

~~~text
controller
  → DTO i walidacja strukturalna
  → application service
  → domain policy / domain service
  → repository i adaptery
  → PostgreSQL albo prywatny storage
~~~

### Controller

- mapuje HTTP na przypadek użycia;
- pobiera tożsamość z kontekstu;
- nie wylicza statusu i nie buduje ścieżek pliku.

### Application service

- koordynuje przypadek użycia;
- ustala jedną chwilę now przez Clock;
- otwiera transakcję;
- zapisuje audyt.

### Domain policy

- waliduje daty;
- wylicza status efektywny;
- decyduje o możliwości zwrotu;
- decyduje o dostępie do PDF;
- nie zna HTTP ani ORM.

### Repository

- wykonuje jawne projekcje;
- egzekwuje granice zapytań;
- ukrywa szczegóły Prisma;
- wspiera transakcje SERIALIZABLE dla reguły duplikatu.

## 6. Czas i status wypożyczenia

### 6.1 Jedna chwila operacji

Clock.now() jest wywoływane raz na początku przypadku użycia. Wynik jest
przekazywany do walidacji, zapytań, funkcji statusu i odpowiedzi. Testy używają
kontrolowanego zegara.

### 6.2 Funkcja statusu

~~~text
effectiveStatus(storedStatus, dueAt, now):
  if storedStatus == RETURNED:
    return RETURNED
  if dueAt <= now:
    return EXPIRED
  return ACTIVE
~~~

Funkcja jest używana przez:

- listę i szczegóły czytelnika;
- listę i szczegóły bibliotekarza;
- filtr statusu;
- możliwość wcześniejszego zwrotu;
- kontrolę pobrania PDF.

EXPIRED nie jest zapisywany. Dzięki temu brak crona nie tworzy okna, w którym
przeterminowany rekord nadal daje dostęp.

## 7. Tworzenie wypożyczenia

### 7.1 Przebieg

~~~text
LIBRARIAN + request
→ jedna chwila now
→ walidacja startAt <= now < dueAt oraz startAt < dueAt
→ transakcja SERIALIZABLE
→ odczyt READER
→ odczyt PUBLISHED z PDF
→ sprawdzenie braku stored ACTIVE z dueAt > now dla pary
→ INSERT Loan(storedStatus=ACTIVE, createdById)
→ INSERT AuditEvent
→ commit
~~~

### 7.2 Współbieżność

Zwykłe sprawdź- potem-zapisz przy domyślnej izolacji dopuszcza wyścig. MVP używa
transakcji SERIALIZABLE z ograniczonym ponowieniem błędu serializacji:

1. oba równoległe żądania czytają ten sam predykat;
2. baza zatwierdza najwyżej jeden zgodny zapis;
3. ponowiona operacja drugiego żądania widzi aktywny rekord;
4. API zwraca 409 LOAN_ALREADY_ACTIVE.

Test integracyjny na PostgreSQL jest obowiązkowy. Nie stosuje się unikalności
samego storedStatus, ponieważ niezaktualizowane rekordy po dueAt pozostają
zapisane jako ACTIVE i nie powinny blokować kolejnego wypożyczenia.

## 8. Wcześniejszy zwrot

~~~text
LIBRARIAN
→ jedna chwila now
→ transakcja
→ SELECT Loan FOR UPDATE
→ effectiveStatus
→ tylko ACTIVE
→ UPDATE storedStatus=RETURNED, returnedAt=now
→ INSERT AuditEvent
→ commit
~~~

Blokada rekordu zapewnia, że równoległe zwroty nie nadpisują danych. Jeżeli
dueAt zostało osiągnięte przed ustaloną chwilą operacji, wynik to konflikt
LOAN_NOT_ACTIVE i rekord nie jest zmieniany.

## 9. Wycofanie publikacji

Przejście PUBLISHED→WITHDRAWN:

- usuwa publikację z publicznych projekcji;
- blokuje nowe wypożyczenia;
- nie aktualizuje tabeli loans;
- nie zmienia funkcji efektywnego statusu;
- nie blokuje PDF właścicielowi istniejącego ACTIVE;
- jest audytowane.

Natychmiastowa blokada prawna lub bezpieczeństwa nie ma endpointu w MVP.

## 10. Dostęp do PDF

### 10.1 Granica zaufania

PDF nie znajduje się w katalogu statycznym aplikacji webowej. Klient nie
otrzymuje storageKey ani ścieżki systemowej.

### 10.2 Przepływ czytelnika

~~~text
Bearer access token
→ aktywna sesja i rola READER
→ Loan po id i readerId z sesji
→ effectiveStatus przy bieżącym now
→ wymagane ACTIVE
→ PublicationPdf
→ bezpieczne rozpoznanie storageKey
→ kontrolowana odpowiedź application/pdf
~~~

Status publikacji nie jest warunkiem po utworzeniu wypożyczenia. WITHDRAWN nadal
pozwala pobrać PDF do RETURNED albo dueAt.

### 10.3 Adapter storage

Interfejs adaptera obejmuje:

- zapis zweryfikowanego PDF;
- bezpieczne otwarcie pliku do odczytu;
- sprawdzenie istnienia i metadanych;
- kontrolowane usunięcie osieroconego pliku podczas operacji kompensacyjnej.

Adapter:

- rozwiązuje wyłącznie klucze wygenerowane przez system;
- blokuje traversal i unsafe symlink;
- weryfikuje, że wynik pozostaje w dozwolonym katalogu;
- nie loguje pełnej ścieżki;
- wspiera limit 25 MiB;
- zwraca kontrolowany błąd dla brakującego pliku.

MVP używa kontrolowanej odpowiedzi plikowej przez API, nie podpisanego
publicznego URL.
Frontend pobiera odpowiedź uwierzytelnionym wywołaniem i inicjuje zapis pliku.

## 11. Uwierzytelnianie i sesja

~~~text
register/login
→ Argon2
→ Session i bezpieczny odpowiednik refresh tokenu
→ krótko żyjący access JWT w odpowiedzi
→ rotowany refresh token w HttpOnly cookie

chronione żądanie
→ weryfikacja JWT
→ odczyt Session i User
→ sprawdzenie roli

refresh
→ ochrona CSRF
→ walidacja aktualnego tokenu
→ rotacja

logout
→ unieważnienie Session
→ usunięcie cookie
~~~

Access token pozostaje w pamięci frontendu. Rola pochodzi z bazy, a nie z
żądania rejestracji. Pierwszy LIBRARIAN powstaje przez idempotentny seed z
hasłem dostarczonym zmienną środowiskową.

## 12. Frontend

### Runtime

- React i Vite;
- TypeScript strict;
- SPA bez SSR;
- własna mała warstwa History API zgodnie z ADR-0002;
- brak globalnego magazynu stanu w MVP.

### Granice stanu

- session context — inicjalizacja, użytkownik i access token;
- URL — filtry, sortowanie, paginacja i bezpieczny powrót;
- lokalny stan formularza — dane jeszcze niezastosowane;
- typed API clients — public, auth, reader i librarian;
- wspólny zegar prezentacyjny — odświeżenie statusu nie zastępuje kontroli API.

Frontend może ukryć nieaktualny przycisk po lokalnym upływie dueAt, ale backend
zawsze wykonuje ostateczne sprawdzenie.

## 13. Kontrakty

Pakiet contracts zawiera:

- publiczne projekcje publikacji;
- AuthSessionResponse i CurrentUser;
- ReaderSummary;
- ReaderLoanResponse;
- LibrarianLoanDetails;
- paginację, filtry i model błędów;
- enumy publiczne READER, LIBRARIAN, ACTIVE, RETURNED, EXPIRED oraz statusy
  publikacji.

Pakiet nie eksportuje Prisma Client, storageKey, passwordHash ani modelu
Session.

## 14. Model błędów

~~~json
{
  "code": "LOAN_NOT_ACTIVE",
  "message": "Wypożyczenie nie jest aktywne.",
  "requestId": "uuid",
  "details": []
}
~~~

Nieistniejące i cudze wypożyczenie są dla READER mapowane na ten sam 404.
Znane własne wypożyczenie po terminie może zwrócić 409 LOAN_NOT_ACTIVE bez
ujawniania danych innego użytkownika.

## 15. Obserwowalność

- requestId w żądaniu, odpowiedzi, błędzie i audycie;
- strukturalne logi z redakcją;
- osobne /health i /ready;
- metryki liczby żądań i czasu odpowiedzi są planowane w etapie utwardzenia;
- log odmowy PDF nie zawiera e-maila, tokenu, cookie ani storageKey;
- brak cyklicznego logu wygaszania, ponieważ nie istnieje proces wygaszający.

## 16. Środowiska

### Development

Planowany Docker Compose zawiera:

- workspace;
- web;
- api;
- postgres;
- prywatny wolumen storage.

### Test

- izolowana baza PostgreSQL;
- tymczasowy storage;
- kontrolowany Clock;
- deterministyczny seed;
- brak zależności od czasu hosta w asercjach.

### Produkcja

Obrazy, sekrety, TLS, backup, retencja i monitoring wymagają osobnego etapu
utwardzenia. Dokument nie deklaruje gotowości produkcyjnej.

## 17. Granice wdrożenia

- procesy aplikacyjne działają jako non-root;
- storage nie jest montowany do serwera web jako publiczny;
- API ma tylko minimalne uprawnienia do katalogu PDF;
- migracje wykonuje osobny kontrolowany krok;
- healthcheck nie zapisuje danych;
- graceful shutdown nie przerywa rozpoczętego pobierania bez kontrolowanego
  błędu.
