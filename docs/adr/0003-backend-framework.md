# ADR-0003: Backend NestJS

## Status

Accepted

## Kontekst

Backend potrzebuje modułów, dependency injection, walidacji DTO, guardów roli,
filtra błędów, kontrolowanej odpowiedzi PDF i testów HTTP.

## Decyzja

Backend używa NestJS z adapterem Express i globalnym prefiksem /api/v1.
Dokładna wspierana wersja zostanie przypięta podczas inicjalizacji.

## Konsekwencje

- kontrolery pozostają cienkie;
- logika dat i statusu trafia do czystej warstwy domenowej;
- przypadki użycia trafiają do application services;
- dostęp do bazy i storage odbywa się przez adaptery;
- globalna walidacja używa allowlisty i odrzuca nieznane pola;
- exception filter mapuje frameworkowe wyjątki na stabilny model API;
- graceful shutdown musi uwzględniać trwające pobieranie PDF.

## Odrzucone podejście

Logika effectiveStatus w kontrolerze została odrzucona, ponieważ listy,
szczegóły, zwrot i PDF muszą stosować identyczną regułę.
