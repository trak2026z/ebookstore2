# ADR-0014: Model błędów API

## Status

Accepted

## Decyzja

Każdy kontrolowany błąd JSON ma kształt:

~~~json
{
  "code": "LOAN_ALREADY_ACTIVE",
  "message": "Czytelnik ma już aktywne wypożyczenie tej publikacji.",
  "requestId": "uuid",
  "details": []
}
~~~

Walidacja może zawierać bezpieczne błędy polowe:

~~~json
{
  "field": "dueAt",
  "code": "MUST_BE_IN_FUTURE",
  "message": "Termin zwrotu musi być późniejszy niż bieżąca chwila."
}
~~~

## Mapowanie

- 400 VALIDATION_ERROR;
- 401 UNAUTHORIZED;
- 403 FORBIDDEN;
- 404 NOT_FOUND;
- 409 CONFLICT, LOAN_ALREADY_ACTIVE, LOAN_NOT_ACTIVE,
  PUBLICATION_NOT_AVAILABLE;
- 413 FILE_TOO_LARGE;
- 415 UNSUPPORTED_MEDIA_TYPE;
- 429 RATE_LIMITED;
- 503 FILE_UNAVAILABLE albo DEPENDENCY_UNAVAILABLE;
- 500 INTERNAL_ERROR.

## Polityka ujawniania

- brak i cudze wypożyczenie są dla READER takim samym 404;
- własne nieaktywne wypożyczenie może zwrócić LOAN_NOT_ACTIVE;
- publiczny DRAFT, WITHDRAWN i brak są takim samym 404;
- 5xx nie zawiera stack trace, wyjątku ORM ani ścieżki;
- komunikat logowania nie ujawnia istnienia konta;
- requestId umożliwia korelację bez ujawnienia wnętrza.

## Konsekwencje

Frontend nie zależy od frameworkowego payloadu. Dodanie kodu błędu wymaga
kontraktu i testu. Message jest treścią dla człowieka, a code stabilnym
identyfikatorem logiki UI.
