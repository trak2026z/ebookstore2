# Projekt REST API

Endpointy i odpowiedzi mają status PLANNED. Dokument jest kontraktem
projektowym, nie dowodem istnienia serwera.

## 1. Konwencje

Planowany prefiks:

~~~text
/api/v1
~~~

Zasady:

- JSON poza uploadem i odpowiedzią PDF;
- Authorization: Bearer dla chronionych endpointów;
- refresh token wyłącznie w cookie HttpOnly;
- daty jako RFC 3339 w UTC;
- UUID jako nieprzewidywalne identyfikatory;
- nieznane pola body i parametry query są odrzucane;
- listy używają paginacji page/pageSize;
- sortowanie ma allowlistę i stabilny tiebreaker id;
- każdy błąd ma requestId;
- OpenAPI będzie generowany i weryfikowany testem kontraktu.

Jedna chwila now jest ustalana dla całego żądania. Przykłady dat są fikcyjne.

## 2. Endpointy

### Publiczne

| Metoda | Ścieżka | Cel |
|---|---|---|
| GET | /health | liveness procesu |
| GET | /ready | readiness bazy i storage |
| GET | /authors | słownik autorów |
| GET | /categories | słownik kategorii |
| GET | /publications | lista PUBLISHED |
| GET | /publications/:slug | szczegóły PUBLISHED |
| GET | /publications/:id/cover | kontrolowana okładka |
| POST | /auth/register | rejestracja READER |
| POST | /auth/login | utworzenie sesji |
| POST | /auth/refresh | rotacja sesji |
| POST | /auth/logout | unieważnienie sesji |

### Uwierzytelnione

| Metoda | Ścieżka | Rola |
|---|---|---|
| GET | /auth/me | READER lub LIBRARIAN |

### Czytelnik

| Metoda | Ścieżka | Cel |
|---|---|---|
| GET | /me/loans | własna półka i historia |
| GET | /me/loans/:id | szczegóły własnego wypożyczenia |
| GET | /me/loans/:id/pdf | pobranie PDF dla ACTIVE |

### Bibliotekarz — czytelnicy i wypożyczenia

| Metoda | Ścieżka | Cel |
|---|---|---|
| GET | /librarian/readers | lista READER |
| GET | /librarian/readers/:id | szczegóły READER |
| GET | /librarian/readers/:id/loans | wypożyczenia czytelnika |
| GET | /librarian/loans | wszystkie wypożyczenia |
| POST | /librarian/loans | ręczne utworzenie |
| GET | /librarian/loans/:id | szczegóły |
| POST | /librarian/loans/:id/return | wcześniejszy zwrot |

### Bibliotekarz — katalog

| Metoda | Ścieżka | Cel |
|---|---|---|
| GET | /librarian/authors | lista autorów |
| POST | /librarian/authors | utworzenie autora |
| PATCH | /librarian/authors/:id | edycja autora |
| GET | /librarian/categories | lista kategorii |
| POST | /librarian/categories | utworzenie kategorii |
| PATCH | /librarian/categories/:id | edycja kategorii |
| GET | /librarian/publications | lista wszystkich statusów |
| POST | /librarian/publications | utworzenie DRAFT |
| GET | /librarian/publications/:id | szczegóły administracyjne |
| PATCH | /librarian/publications/:id | edycja |
| PUT | /librarian/publications/:id/pdf | upload lub zastąpienie PDF w DRAFT |
| POST | /librarian/publications/:id/publish | publikacja |
| POST | /librarian/publications/:id/withdraw | wycofanie |

W MVP nie ma endpointów mutujących konto czytelnika, przypisujących rolę,
przedłużających wypożyczenie ani ustawiających EXPIRED.

## 3. Paginacja

Przykład:

~~~json
{
  "items": [],
  "pagination": {
    "page": 1,
    "pageSize": 20,
    "totalItems": 0,
    "totalPages": 0
  }
}
~~~

Reguły:

- page: liczba całkowita >= 1, domyślnie 1;
- pageSize: 1..100, domyślnie 20;
- stabilne sortowanie kończy się id asc;
- page poza zakresem zwraca pustą listę, nie 404.

## 4. Publiczny katalog

### 4.1 GET /publications

Query:

| Parametr | Domyślnie | Reguła |
|---|---|---|
| page | 1 | >= 1 |
| pageSize | 20 | 1..100 |
| query | brak | trim, tytuł, max 100 |
| author | brak | slug |
| category | brak | slug |
| sortBy | publishedAt | publishedAt albo title |
| sortOrder | desc | asc albo desc |

Odpowiedź elementu:

~~~json
{
  "id": "uuid",
  "slug": "algorytmy-w-praktyce",
  "title": "Algorytmy w praktyce",
  "authors": [
    {
      "id": "uuid",
      "displayName": "Jan Kowalski",
      "slug": "jan-kowalski"
    }
  ],
  "categories": [
    {
      "id": "uuid",
      "name": "Informatyka",
      "slug": "informatyka"
    }
  ],
  "format": "PDF",
  "coverUrl": "/api/v1/publications/uuid/cover"
}
~~~

Niepubliczne są: status, storageKey, ścieżka, checksum oraz dane audytowe.

### 4.2 GET /publications/:slug

Rozszerza element listy o:

- isbn;
- description.

DRAFT, WITHDRAWN i brak zwracają taki sam 404 NOT_FOUND.

### 4.3 GET /publications/:id/cover

Zwraca okładkę wyłącznie dla PUBLISHED. DRAFT, WITHDRAWN, brak publikacji albo
brak okładki dają taki sam 404 NOT_FOUND. Odpowiedź nie ujawnia coverKey ani
ścieżki storage.

## 5. Auth

### 5.1 POST /auth/register

Request:

~~~json
{
  "email": "reader@example.test",
  "password": "minimum-12-chars",
  "displayName": "Czytelnik"
}
~~~

Reguły:

- e-mail jest trimowany, normalizowany do małych liter i ma maksymalnie 320
  znaków;
- hasło ma 12–128 znaków;
- displayName jest opcjonalne, po trimowaniu ma 1–120 znaków;
- pole role jest niedozwolone;
- backend zawsze zapisuje READER;
- konto i pierwsza sesja powstają atomowo;
- odpowiedź 201 ma envelope sesji jak login;
- duplikat e-mail zwraca neutralny 409 CONFLICT.

### 5.2 POST /auth/login

~~~json
{
  "email": "reader@example.test",
  "password": "secret-value"
}
~~~

Przykładowa odpowiedź:

~~~json
{
  "accessToken": "token",
  "tokenType": "Bearer",
  "expiresIn": 900,
  "user": {
    "id": "uuid",
    "email": "reader@example.test",
    "displayName": "Czytelnik",
    "role": "READER",
    "createdAt": "2026-08-03T08:00:00.000Z"
  }
}
~~~

Odpowiedź ustawia rotowany refresh token w cookie HttpOnly. Błąd 401 nie
ujawnia, czy konto istnieje.

### 5.3 POST /auth/refresh

- odczytuje token wyłącznie z cookie;
- wymaga ochrony CSRF;
- weryfikuje sesję, podpis, generację, hash i termin;
- rotuje token;
- wykrycie starszej poprawnie podpisanej generacji unieważnia rodzinę;
- zwraca nowy envelope access tokenu;
- 401 nie ujawnia przyczyny.

### 5.4 POST /auth/logout

- wymaga ochrony CSRF;
- unieważnia bieżącą sesję, jeśli można ją ustalić;
- usuwa cookie;
- jest bezpieczny przy ponowieniu;
- nie polega na samym wyczyszczeniu frontendu.

## 6. Moje wypożyczenia

### 6.1 GET /me/loans

Query:

| Parametr | Reguła |
|---|---|
| page, pageSize | standardowa paginacja |
| status | ACTIVE, RETURNED albo EXPIRED |
| sortBy | startAt albo dueAt |
| sortOrder | asc albo desc |

Filtr statusu używa efektywnego statusu dla jednej chwili now:

- ACTIVE: storedStatus ACTIVE i dueAt > now;
- EXPIRED: storedStatus ACTIVE i dueAt <= now;
- RETURNED: storedStatus RETURNED.

Element odpowiedzi:

~~~json
{
  "id": "uuid",
  "publication": {
    "id": "uuid",
    "slug": "algorytmy-w-praktyce",
    "title": "Algorytmy w praktyce",
    "authors": ["Jan Kowalski"],
    "catalogStatus": "WITHDRAWN"
  },
  "status": "ACTIVE",
  "startAt": "2026-08-01T08:00:00.000Z",
  "dueAt": "2026-08-08T08:00:00.000Z",
  "returnedAt": null,
  "canDownloadPdf": true
}
~~~

catalogStatus pozwala UI pokazać wycofanie. Nie wpływa na canDownloadPdf dla
istniejącego ACTIVE.

### 6.2 GET /me/loans/:id

Zwraca własny rekord. Brak i cudzy rekord dają identyczny 404 NOT_FOUND.

### 6.3 GET /me/loans/:id/pdf

Warunki:

- aktywna sesja READER;
- Loan należy do readerId z sesji;
- efektywny status wynosi ACTIVE;
- PublicationPdf istnieje fizycznie.

Odpowiedź 200:

- Content-Type: application/pdf;
- Content-Disposition: attachment z bezpieczną nazwą;
- Content-Length;
- Cache-Control: private, no-store;
- X-Content-Type-Options: nosniff.

Błędy:

- brak albo cudza własność: 404 NOT_FOUND;
- własny RETURNED albo EXPIRED: 409 LOAN_NOT_ACTIVE;
- brak fizycznego pliku: 503 FILE_UNAVAILABLE bez storageKey.

WITHDRAWN nie jest błędem dla istniejącego ACTIVE.

## 7. Czytelnicy dla bibliotekarza

### 7.1 GET /librarian/readers

Query:

| Parametr | Reguła |
|---|---|
| page, pageSize | standardowa paginacja |
| query | e-mail lub displayName, trim, max 100 |
| sortBy | createdAt, email albo displayName |
| sortOrder | asc albo desc |

API zawsze filtruje role = READER. Odpowiedź nie zawiera passwordHash, sesji ani
tokenów.

### 7.2 GET /librarian/readers/:id

Zwraca podstawowe dane READER oraz liczniki:

- activeLoans;
- returnedLoans;
- expiredLoans.

Użytkownik LIBRARIAN pod wskazanym id nie jest czytelnikiem i zwraca 404.

### 7.3 GET /librarian/readers/:id/loans

Używa paginacji i efektywnego filtra statusu jak /me/loans. Zwraca także
createdBy podstawowego rekordu.

## 8. Wypożyczenia bibliotekarza

### 8.1 POST /librarian/loans

Request:

~~~json
{
  "readerId": "uuid",
  "publicationId": "uuid",
  "startAt": "2026-08-03T09:00:00.000Z",
  "dueAt": "2026-08-10T09:00:00.000Z"
}
~~~

Backend:

1. ustala now raz;
2. waliduje startAt <= now, dueAt > now i dueAt > startAt;
3. wymaga użytkownika READER;
4. wymaga Publication PUBLISHED z PDF;
5. w transakcji SERIALIZABLE sprawdza brak aktywnego duplikatu;
6. zapisuje storedStatus ACTIVE i createdById z sesji;
7. zapisuje audyt.

Odpowiedzi:

- 201 — utworzony jeden rekord;
- 400 VALIDATION_ERROR — daty lub struktura;
- 404 NOT_FOUND — brak czytelnika albo publikacji;
- 409 PUBLICATION_NOT_AVAILABLE — nieopublikowana lub bez PDF;
- 409 LOAN_ALREADY_ACTIVE — aktywny duplikat, także po rozwiązaniu wyścigu.

### 8.2 GET /librarian/loans

Query:

- page, pageSize;
- readerId;
- publicationId;
- status efektywny;
- createdFrom, createdTo;
- sortBy: createdAt, startAt albo dueAt;
- sortOrder.

### 8.3 GET /librarian/loans/:id

Oprócz wspólnych danych zwraca rozróżnienie:

~~~json
{
  "storedStatus": "ACTIVE",
  "status": "EXPIRED",
  "returnedAt": null
}
~~~

Pozwala to wyjaśnić brak mutacji do EXPIRED.

### 8.4 POST /librarian/loans/:id/return

Body jest puste.

W transakcji:

- rekord jest blokowany;
- status efektywny jest wyliczany dla jednej chwili now;
- tylko ACTIVE przechodzi do storedStatus RETURNED;
- returnedAt otrzymuje now;
- powstaje AuditEvent.

Odpowiedzi:

- 200 — RETURNED;
- 404 — brak rekordu;
- 409 LOAN_NOT_ACTIVE — już RETURNED albo efektywnie EXPIRED.

Endpoint nie przedłuża dueAt i nie przyjmuje nowego statusu z body.

## 9. Katalog bibliotekarza

### 9.1 Publication write model

Tworzenie i edycja przyjmują wyłącznie:

- title;
- slug;
- isbn;
- description;
- authorIds;
- categoryIds;
- opcjonalną okładkę w osobnym kontrolowanym przepływie.

status, publishedAt, withdrawnAt i storageKey nie podlegają mass assignment.

### 9.2 PUT /librarian/publications/:id/pdf

- multipart/form-data;
- tylko DRAFT;
- dokładnie jeden plik;
- maksymalnie 25 MiB;
- rozszerzenie .pdf, media type application/pdf i sygnatura PDF muszą być
  zgodne;
- nazwa klienta nie staje się ścieżką storage;
- zapis metadanych i operacja pliku mają kontrolowaną kompensację;
- odpowiedź nie zawiera storageKey.

### 9.3 POST publish

Wymaga:

- DRAFT;
- kompletnego tytułu, opisu i ISBN;
- co najmniej jednego autora i kategorii;
- PublicationPdf.

Sukces zapisuje PUBLISHED i publishedAt. Ponowienie dla PUBLISHED zwraca
konflikt.

### 9.4 POST withdraw

Wymaga PUBLISHED. Sukces zapisuje WITHDRAWN i withdrawnAt. Operacja:

- nie aktualizuje Loan;
- nie usuwa PublicationPdf;
- nie blokuje PDF istniejącego ACTIVE;
- blokuje nowe POST /librarian/loans.

## 10. Model błędu

~~~json
{
  "code": "VALIDATION_ERROR",
  "message": "Dane są niepoprawne.",
  "requestId": "uuid",
  "details": [
    {
      "field": "dueAt",
      "code": "MUST_BE_IN_FUTURE",
      "message": "Termin zwrotu musi być późniejszy niż bieżąca chwila."
    }
  ]
}
~~~

Podstawowe mapowanie:

| HTTP | Kod |
|---:|---|
| 400 | VALIDATION_ERROR |
| 401 | UNAUTHORIZED |
| 403 | FORBIDDEN |
| 404 | NOT_FOUND |
| 409 | CONFLICT, LOAN_ALREADY_ACTIVE, LOAN_NOT_ACTIVE, PUBLICATION_NOT_AVAILABLE |
| 413 | FILE_TOO_LARGE |
| 415 | UNSUPPORTED_MEDIA_TYPE |
| 429 | RATE_LIMITED |
| 503 | FILE_UNAVAILABLE, DEPENDENCY_UNAVAILABLE |
| 500 | INTERNAL_ERROR |

Stack trace, wyjątek ORM i ścieżka pliku nie są publiczne.

## 11. Reguły bezpieczeństwa kontraktu

- readerId dla /me pochodzi wyłącznie z sesji;
- createdById pochodzi wyłącznie z sesji LIBRARIAN;
- rola rejestracji pochodzi wyłącznie z backendu;
- status efektywny pochodzi z domeny, nie z body;
- storedStatus nie podlega ogólnej edycji;
- endpoint PDF sprawdza czas przy każdym żądaniu;
- query i sortowanie używają allowlisty;
- odpowiedzi są jawnymi projekcjami;
- odnośniki do PDF nie zawierają tokenu w URL;
- endpointy cookie wymagają CSRF, a pozostałe mutacje używają Bearer.

## 12. Ewolucja API

- kontrakt i test producenta poprzedzają implementację UI;
- additive change jest preferowane przed usunięciem pola;
- zmiana semantyki statusu wymaga nowego ADR;
- modeli ORM nie publikuje się jako DTO;
- OpenAPI jest generowany z tego samego źródła co walidacja;
- przykład odpowiedzi nie jest testem;
- breaking change wymaga wersji, migracji klienta i okresu deprecjacji.
