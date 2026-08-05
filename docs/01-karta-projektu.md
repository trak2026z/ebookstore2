# Karta projektu — eBiblioteka

## 1. Cel

Zaprojektować i w kolejnych sprintach dydaktycznych zbudować aplikację webową,
która umożliwia bibliotekarzowi ręczne wypożyczenie publikacji PDF
zarejestrowanemu czytelnikowi, a czytelnikowi bezpieczne pobranie pliku w czasie
ważnego wypożyczenia.

## 2. Wartość dydaktyczna

Projekt obejmuje pionowy przekrój typowej aplikacji:

- analizę wymagań i granic MVP;
- model danych z historią i regułami czasowymi;
- SPA, REST API i relacyjną bazę danych;
- uwierzytelnianie, autoryzację ról i ochronę własności;
- bezpieczny, prywatny dostęp do plików;
- transakcje i test współbieżności;
- testy jednostkowe, integracyjne i E2E;
- Docker-first, CI/CD i podstawową operacyjność.

## 3. Interesariusze

| Interesariusz | Potrzeba |
|---|---|
| Czytelnik | znaleźć publikację i korzystać z własnych ważnych wypożyczeń |
| Bibliotekarz | zarządzać katalogiem oraz ręcznie przypisywać publikacje |
| Zespół studencki | otrzymać jednoznaczny, możliwy do testowania zakres |
| Prowadzący | ocenić analizę, architekturę, bezpieczeństwo i jakość procesu |

## 4. Zakres MVP

- publiczny katalog publikacji;
- rejestracja konta READER;
- logowanie, odtworzenie i unieważnienie sesji;
- konto LIBRARIAN utworzone przez seed;
- katalog autorów, kategorii, publikacji i jednego PDF na publikację;
- read-only lista, wyszukiwanie i szczegóły czytelników;
- ręczne tworzenie wypożyczeń;
- wcześniejszy zwrot aktywnego wypożyczenia;
- efektywny EXPIRED wyliczany z dueAt;
- własna półka i historia czytelnika;
- chronione pobieranie PDF;
- audyt operacji krytycznych;
- przygotowanie do uruchamiania w kontenerach i automatycznej jakości.

## 5. Poza MVP

- sprzedaż i wszystkie funkcje finansowe;
- samodzielne wypożyczanie, rezerwacje i kolejki;
- limity licencji i egzemplarzy;
- planowanie przyszłych wypożyczeń;
- przedłużanie i automatyczne odnawianie;
- cron lub worker do wygaszania;
- osobny administrator i zarządzanie bibliotekarzami;
- mutowanie kont czytelników przez bibliotekarza;
- EPUB, czytnik online, streaming i DRM;
- awaryjne odebranie aktywnego dostępu;
- wdrożenie do realnej instytucji bez dodatkowej analizy prawnej.

## 6. Planowany stos

Decyzje dotyczą rodzin technologii są zaakceptowane, natomiast dokładne
wspierane wersje zostaną przypięte w artefaktach inicjalizacyjnych i
zweryfikowane przed instalacją.

| Warstwa | Plan |
|---|---|
| Język | TypeScript w trybie strict |
| Monorepo | npm workspaces |
| Backend | NestJS z adapterem Express |
| Baza | PostgreSQL |
| ORM | Prisma z wersjonowanymi migracjami |
| Frontend | React i Vite, SPA |
| API | REST pod prefiksem /api/v1 |
| Testy | Vitest, Testing Library, Supertest i E2E |
| Development | Docker Compose |
| Pliki | prywatny adapter storage, tylko PDF |

## 7. Kluczowe rezultaty dokumentacyjne

1. zatwierdzona koncepcja i granice MVP;
2. persony, przypadki użycia i kryteria akceptacji;
3. wymagania funkcjonalne i jakościowe z identyfikatorami;
4. projekt UX i dostępności;
5. architektura systemu i model zagrożeń;
6. model danych i reguły spójności;
7. kontrakt REST;
8. plan implementacji, testów i wdrożenia;
9. ADR-y dla decyzji przekrojowych.

## 8. Założenia

- środowisko MVP jest demonstracyjne i używa fikcyjnych danych;
- seed dostarcza około 20 przykładowych publikacji i pierwszego bibliotekarza;
- sekret bibliotekarza nie jest zapisany w repozytorium ani dokumentacji;
- publikacje nie mają limitu jednoczesnych wypożyczeń między różnymi
  czytelnikami;
- daty API reprezentują chwile w UTC;
- plik pobrany na urządzenie pozostaje poza dalszą kontrolą systemu.

## 9. Ograniczenia projektowe

- brak kodu oznacza, że wszystkie elementy wykonawcze mają status PLANNED;
- nie dodaje się zależności ani konfiguracji w etapie dokumentacyjnym;
- implementacja ma następować sprintami dydaktycznymi domykanymi zakresem, nie
  kalendarzem;
- każde zadanie ma jednego właściciela wspomaganego przez AI i rozmiar jednego
  możliwego do przeglądu PR-u;
- publiczne API i migracje nie mogą wyprzedzać decyzji domenowych;
- rozwiązanie nie może być przedstawiane jako gotowe produkcyjnie bez dowodów.

## 10. Definition of Ready zadania

Zadanie może wejść do implementacji, gdy:

- ma ID, jednego właściciela, jeden rezultat i kryteria akceptacji;
- mieści się w jednym możliwym do przeglądu PR-ze;
- podczas refinementu przed sprintem wskazuje powiązane wymagania, przypadki
  użycia i ADR-y;
- zależne reguły biznesowe są rozstrzygnięte;
- kontrakt API oraz zmiana modelu danych są opisane;
- znane są scenariusze bezpieczeństwa i przypadki negatywne;
- plan migracji i rollbacku jest jawny;
- wybrano najwęższy sensowny zestaw testów i komend local gate;
- właściciel rozumie plan i odpowiada za weryfikację wyników AI.

## 11. Definition of Done zadania

Zadanie może otrzymać VERIFIED, gdy:

- kod, migracje i kontrakty odpowiadają dokumentacji;
- format, typecheck, lint, testy i build przechodzą;
- testy obejmują kryteria akceptacji i regresje;
- operacje na danych czytelnika mają testy własności;
- zmiany wypożyczeń mają testy czasu i współbieżności;
- zmiany dostępu do PDF mają testy pozytywne i negatywne;
- dokumentacja, ADR oraz runbook są aktualne;
- właściciel przejrzał pełny diff;
- powstały logiczny commit, push gałęzi i PR powiązane z ID zadania;
- CI oraz wymagane review przeszły, a PR został scalony;
- wskazano ryzyka, rollback, link do PR-u i powtarzalny dowód.

## 12. Kryterium ukończenia MVP

MVP jest ukończone dopiero, gdy w czystym środowisku można powtarzalnie:

1. zarejestrować czytelnika;
2. zalogować bibliotekarza utworzonego przez seed;
3. znaleźć czytelnika i opublikowaną publikację;
4. utworzyć ważne wypożyczenie;
5. zalogować czytelnika i pobrać PDF;
6. zablokować pobranie po RETURNED oraz po dueAt;
7. potwierdzić zachowanie historii i reguły wycofania;
8. przejść wymagane bramki jakości i bezpieczeństwa.
