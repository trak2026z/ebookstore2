# Dokumentacja projektu eBiblioteka

Aktualizacja: 2026-08-03

## 1. Status projektu

eBiblioteka jest dydaktycznym projektem greenfield. Kod aplikacji, konfiguracja
uruchomieniowa, migracje, testy i środowiska wdrożeniowe jeszcze nie istnieją.
Dokumentacja opisuje zatwierdzony zakres MVP i planowane rozwiązania. Nie jest
dowodem ich implementacji.

Punktem wejścia jest [koncepcja produktu](./00-koncepcja-produktu.md).

## 2. Cel produktu

eBiblioteka udostępnia publiczny katalog publikacji cyfrowych. Czytelnik
samodzielnie zakłada konto i przegląda swoje wypożyczenia. Bibliotekarz ręcznie
tworzy wypożyczenia, zarządza katalogiem i ma tylko odczytowy dostęp do danych
czytelników.

MVP nie jest księgarnią. Nie zawiera koszyka, płatności, zamówień, rezerwacji,
kolejek, limitów licencji ani samodzielnego wypożyczania przez czytelnika.

## 3. Statusy dokumentacji

| Status | Znaczenie |
|---|---|
| PROPOSED | propozycja oczekująca na decyzję |
| APPROVED | zaakceptowana koncepcja lub decyzja dokumentacyjna |
| PLANNED | zatwierdzony zakres bez istniejącej implementacji |
| IMPLEMENTED | artefakt istnieje, lecz pełna weryfikacja nie została zakończona |
| VERIFIED | implementacja ma powtarzalne dowody spełnienia wymagań |
| SUPERSEDED | decyzję zastąpiono nowszą decyzją |

Status ADR opisuje ważność decyzji, a nie stan kodu.

## 4. Planowany obraz MVP

| Obszar | Status |
|---|---|
| Koncepcja produktu i granice MVP | APPROVED |
| Role READER i LIBRARIAN | APPROVED |
| Publiczny katalog publikacji | PLANNED |
| Rejestracja, logowanie i unieważnialna sesja | PLANNED |
| Zarządzanie publikacjami i jednym plikiem PDF | PLANNED |
| Wyszukiwanie i podgląd czytelników przez bibliotekarza | PLANNED |
| Ręczne tworzenie i wcześniejsze kończenie wypożyczeń | PLANNED |
| Efektywny status ACTIVE, RETURNED albo EXPIRED | APPROVED |
| Widok Moje wypożyczenia i historia czytelnika | PLANNED |
| Chronione pobieranie PDF | PLANNED |
| Docker-first, testy i CI/CD | PLANNED |
| Sprinty dydaktyczne i gate każdego zadania przez PR | APPROVED |

## 5. Mapa dokumentacji

| Dokument | Odpowiedzialność |
|---|---|
| [00-koncepcja-produktu](./00-koncepcja-produktu.md) | cel, reguły biznesowe i granice MVP |
| [01-karta-projektu](./01-karta-projektu.md) | zakres przedsięwzięcia i kryteria ukończenia |
| [02-persony-i-przypadki-uzycia](./02-persony-i-przypadki-uzycia.md) | aktorzy, historie i przepływy |
| [03-wymagania-i-backlog](./03-wymagania-i-backlog.md) | wymagania funkcjonalne i jakościowe |
| [04-projekt-ux-ui](./04-projekt-ux-ui.md) | architektura informacji i zachowanie ekranów |
| [05-architektura](./05-architektura.md) | granice systemu i odpowiedzialności modułów |
| [06-model-danych](./06-model-danych.md) | model logiczny, ograniczenia i indeksy |
| [07-api](./07-api.md) | planowany kontrakt REST |
| [08-plan-implementacji](./08-plan-implementacji.md) | sprinty dydaktyczne, zadania i quality gate'y |
| [09-runbook](./09-runbook.md) | wymagania operacyjne przed implementacją |
| [adr](./adr/README.md) | rejestr decyzji architektonicznych |

## 6. Źródła prawdy

Przed powstaniem kodu obowiązuje kolejność:

1. koncepcja produktu i decyzje interesariusza;
2. zaakceptowane ADR-y;
3. wymagania wraz z kryteriami akceptacji;
4. projekty danych, API i UX;
5. plan implementacji.

Po rozpoczęciu implementacji stan faktyczny potwierdzają kolejno: migracje i
kod, kontrakty API, testy automatyczne, zweryfikowane smoke testy i dokumentacja
operacyjna.

## 7. Niezmienne granice MVP

- wypożyczenie tworzy wyłącznie bibliotekarz;
- data rozpoczęcia nie może leżeć w przyszłości, a termin zwrotu musi leżeć w
  przyszłości i po dacie rozpoczęcia;
- czytelnik nie może mieć dwóch efektywnie aktywnych wypożyczeń tej samej
  publikacji;
- status EXPIRED jest wyliczany z terminu zwrotu, bez zadania harmonogramowanego;
- publikacja ma w MVP jeden prywatny plik PDF;
- zwrot, wygaśnięcie lub brak własności blokuje kolejne pobrania;
- wycofanie publikacji blokuje nowe wypożyczenia, ale nie kończy istniejących;
- wcześniej pobranej kopii PDF nie można usunąć z urządzenia czytelnika.

## 8. Reguła aktualizacji

Zmiana roli, cyklu wypożyczenia, warunku dostępu do PDF, statusu publikacji,
kontraktu API, modelu danych, trasy, sesji, storage albo procesu jakości wymaga
aktualizacji wszystkich zależnych dokumentów i odpowiedniego ADR w tym samym
zestawie zmian. Status VERIFIED wymaga wskazania powtarzalnego dowodu.

Każde przyszłe zadanie implementacyjne ma jednego właściciela wspomaganego przez
AI i kończy się lokalnym gate'em, commitem, pushem, PR-em, CI, review oraz merge
zgodnie z ADR-0020.


## Zarządzanie projektem

- [Sprint 0 — fundament i egzekwowalna jakość](docs/project-management/sprints/sprint-0.md)