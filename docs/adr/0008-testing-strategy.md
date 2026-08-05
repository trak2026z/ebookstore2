# ADR-0008: Strategia testów

## Status

Accepted

## Kontekst

Największe ryzyka MVP dotyczą czasu, roli, własności, wyścigu dwóch zapisów i
prywatnego pliku. Sama duża liczba testów jednostkowych nie daje dowodu dla tych
granic.

## Decyzja

Warstwy:

- Vitest dla funkcji domenowych i Clock;
- testy Nest HTTP z Supertest;
- testy Prisma na rzeczywistym PostgreSQL;
- React Testing Library dla formularzy, stanów i dostępności;
- test adaptera storage na katalogu tymczasowym;
- E2E głównego przepływu w środowisku kontenerowym;
- smoke od czystej bazy, seedu i storage.

Obowiązkowe klasy testów:

- startAt/dueAt przed, równe i po now;
- priorytet RETURNED i wyliczenie EXPIRED;
- brak aktywnego duplikatu, także dwa równoległe żądania;
- IDOR listy, szczegółu i PDF;
- role READER/LIBRARIAN;
- blokada PDF po RETURNED i dueAt;
- zachowanie ACTIVE po WITHDRAWN;
- traversal, typ, rozmiar i nagłówki PDF;
- rotacja, logout, CSRF i reuse sesji;
- pełny przepływ rejestracja→ręczne wypożyczenie→pobranie→blokada.

## Reguły

- testy czasu używają wstrzykniętego zegara, nie sleep;
- test współbieżności działa na PostgreSQL;
- dane są fikcyjne i deterministyczne;
- regresja powstaje razem z poprawką;
- przypadek pozytywny nie zastępuje negatywnego testu własności;
- test nie może odczytywać prywatnych ścieżek w asercji kontraktu;
- testy i wymagane rozszerzenie CI powstają w tym samym zadaniu co zmiana;
- deklaracja AI nie zastępuje wyniku uruchomionej komendy;
- pełna dostępna bramka jest uruchamiana przed oznaczeniem VERIFIED;
- każde zadanie przechodzi gate Pull Requestu opisany w ADR-0020.

## Ograniczenia

Dokładne narzędzie browser E2E zostanie wybrane przed Sprintem 7 i wymaga
osobnego uzasadnienia zależności. Automatyczny audyt dostępności nie zastępuje
testu klawiaturą i przeglądu ręcznego.
