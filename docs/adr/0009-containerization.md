# ADR-0009: Docker Compose development

## Status

Accepted

## Kontekst

Zespół potrzebuje powtarzalnego środowiska bez lokalnego Node.js i PostgreSQL.
API musi mieć prywatny storage, którego nie widzi serwer web.

## Decyzja

Planowane usługi:

- workspace;
- api;
- web;
- postgres.

Planowane wolumeny:

- zależności workspace;
- dane PostgreSQL;
- prywatne PDF dostępne tylko API.

Zasady:

- przypięta wersja Node w obrazie;
- non-root;
- no-new-privileges;
- cap_drop tam, gdzie wykonalne;
- healthcheck PostgreSQL, API i web;
- bind mount źródeł wyłącznie w development;
- storage nie jest montowany do web;
- osobne obrazy produkcyjne w etapie utwardzenia.

## Konsekwencje

- host potrzebuje Git, Docker i Compose;
- narzędzia bazodanowe działają w kontenerze;
- uprawnienia wolumenu muszą zostać sprawdzone na wspieranych hostach;
- Dockerfile developerski nie jest dowodem bezpiecznego obrazu produkcyjnego;
- dokładne komendy powstają dopiero wraz z konfiguracją i testem runbooka.
