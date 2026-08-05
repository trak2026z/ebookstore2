# ADR-0019: Wycofanie publikacji i dostęp do PDF

## Status

Accepted

## Kontekst

Bibliotekarz musi móc usunąć publikację z bieżącej oferty bez niszczenia
historii i bez niespodziewanego odebrania trwającego wypożyczenia. Jednocześnie
PDF nie może być publicznym zasobem.

## Decyzja

### Cykl publikacji

- DRAFT — przygotowanie metadanych i PDF;
- PUBLISHED — widoczna publicznie i możliwa do nowego wypożyczenia;
- WITHDRAWN — ukryta publicznie i niedostępna dla nowych wypożyczeń.

Dozwolone przejścia MVP:

- DRAFT→PUBLISHED;
- PUBLISHED→WITHDRAWN.

### Skutek wycofania

WITHDRAWN:

- usuwa pozycję z publicznego katalogu;
- blokuje nowe wypożyczenia;
- nie aktualizuje istniejących Loan;
- nie zmienia dueAt ani storedStatus;
- nie blokuje PDF właścicielowi efektywnie ACTIVE;
- pozostaje widoczne w półce i historii wraz ze znacznikiem wycofania.

Po RETURNED albo EXPIRED nie można utworzyć nowego wypożyczenia WITHDRAWN.

### Plik

- tylko PDF;
- najwyżej jeden bieżący plik na Publication;
- prywatny storage;
- kontrolowana odpowiedź plikowa przez API;
- własność i effectiveStatus sprawdzane przy każdym pobraniu;
- RETURNED i EXPIRED blokują kolejne próby;
- zwykłe WITHDRAWN nie blokuje ACTIVE.

Upload lub zastąpienie PDF jest dozwolone tylko dla DRAFT. Opublikowana treść nie
jest podmieniana w trakcie aktywnych wypożyczeń.

### Ograniczenie

Kopii pobranej wcześniej nie można usunąć z urządzenia. System kontroluje
wyłącznie kolejne pobrania. Czytnik online, EPUB, DRM i natychmiastowa blokada
prawna lub bezpieczeństwa są poza MVP.

## Konsekwencje pozytywne

- stabilna historia;
- przewidywalny termin dla czytelnika;
- wycofanie nie pełni dwóch sprzecznych funkcji;
- prosta polityka pliku;
- brak publicznego URL omijającego Loan.

## Konsekwencje negatywne

- bibliotekarz nie może awaryjnie odebrać aktywnego dostępu w MVP;
- błędnego PDF w PUBLISHED nie można po cichu zastąpić;
- prywatne pobieranie obciąża API;
- brak technicznej kontroli nad już pobraną kopią.

## Odrzucone warianty

- zakończenie wszystkich Loan przy WITHDRAWN;
- usunięcie publikacji i historii;
- publiczny katalog plików;
- podpisany URL bez ponownego sprawdzenia czasu;
- wiele formatów i plików;
- natychmiastowa operacja BLOCKED w prostym MVP.

## Zależności

- ADR-0007 — mechanizm prywatnego storage;
- ADR-0017 — ręczne wypożyczenie;
- ADR-0018 — status efektywny;
- ADR-0013 — audyt publikacji i odmów.
