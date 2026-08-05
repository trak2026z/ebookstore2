# ADR-0001: Monorepo npm workspaces

## Status

Accepted

## Kontekst

SPA, REST API, kontrakty, konfiguracje jakości i narzędzia testowe zmieniają się
razem. Projekt dydaktyczny powinien umożliwiać jeden przegląd zmiany obejmujący
producenta i konsumenta kontraktu.

## Decyzja

Repozytorium używa npm workspaces:

~~~text
apps/*
packages/*
~~~

Obowiązuje jeden root lockfile i wspólna bramka jakości. Planowane pakiety:

- apps/api;
- apps/web;
- packages/contracts;
- packages/tsconfig;
- packages/eslint-config;
- packages/test-utils.

## Konsekwencje

Pozytywne:

- wspólne typy bez publikacji do zewnętrznego rejestru;
- atomowa zmiana API i frontendu;
- jedna wersja narzędzi i runtime;
- prostszy Docker-first oraz CI.

Negatywne:

- jeden graf zależności może zwiększyć czas instalacji;
- zmiana kontraktu wymaga testów obu aplikacji;
- opcjonalne zależności natywne muszą być zgodne z kontenerem Linux.

## Ograniczenia

Pakiet contracts nie eksportuje modeli ORM, passwordHash, Session, storageKey
ani ścieżek plików. Dokładne wersje runtime są przypinane przy inicjalizacji, a
nie deklarowane jako aktualne na podstawie samej dokumentacji.
