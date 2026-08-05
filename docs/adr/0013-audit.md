# ADR-0013: Audyt zdarzeń

## Status

Accepted with scope

## Kontekst

Historia Loan opisuje stan domeny, lecz nie zastępuje informacji o aktorze i
żądaniu, które wykonało krytyczną operację. Audyt nie może stać się kopią
pełnych payloadów ani magazynem sekretów.

## Zakres MVP

Audytowane są:

- rejestracja czytelnika;
- utworzenie, unieważnienie i wykryte ponowne użycie sesji;
- utworzenie i istotna edycja publikacji;
- upload PDF;
- publikacja i wycofanie;
- utworzenie wypożyczenia;
- wcześniejszy zwrot;
- wybrane odmowy dostępu do PDF, jeśli polityka ograniczy wolumen.

Samo osiągnięcie dueAt nie tworzy AuditEvent. EXPIRED jest wynikiem funkcji
czasu, nie operacją systemową.

## Minimalny zapis

- occurredAt;
- actorUserId, jeśli istnieje;
- action;
- resourceType i resourceId;
- requestId;
- zminimalizowane metadata.

## Dane zabronione

- hasło i passwordHash;
- access lub refresh token;
- cookie i nagłówek Authorization;
- storageKey i pełna ścieżka;
- zawartość PDF;
- pełne body rejestracji, logowania albo uploadu.

## Konsekwencje

- zapis audytu operacji domenowej jest częścią tej samej transakcji DB;
- awaria audytu dla operacji krytycznej powoduje rollback;
- interfejs przeglądania audytu jest poza MVP;
- retencja i eksport wymagają decyzji przed realnym wdrożeniem;
- test redakcji jest obowiązkowy.
