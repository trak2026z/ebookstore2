# ADR-0002: Frontend React i Vite

## Status

Accepted

## Kontekst

MVP jest aplikacją interaktywną po zalogowaniu, nie wymaga SSR ani indeksowania
chronionych widoków. Zespół ma ćwiczyć jawny stan sesji, formularze i kontrakty
API.

## Decyzja

- React;
- Vite;
- TypeScript strict;
- SPA bez SSR;
- mała własna warstwa History API;
- Testing Library i Vitest;
- usługa web w Compose.

Dokładne wspierane wersje zostaną przypięte i przetestowane w etapie
inicjalizacyjnym.

## Konsekwencje

Pozytywne:

- mały runtime;
- szybki cykl developerski;
- czytelna granica REST;
- łatwe testy komponentów.

Negatywne:

- brak SSR;
- publiczny katalog jest renderowany po stronie klienta;
- routing i direct-route fallback wymagają własnych testów;
- własna warstwa routingu nie może rozrosnąć się do osobnego frameworka.

## Warunek ponownej oceny

Jeżeli pojawią się zagnieżdżone layouty, rozbudowane ładowanie tras lub wymóg
SSR, należy rozważyć bibliotekę routera albo framework i zapisać nowy ADR.
