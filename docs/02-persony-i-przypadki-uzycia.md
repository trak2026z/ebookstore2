# Persony i przypadki użycia

## 1. Persony

### 1.1 Marta — gościni katalogu

Marta chce sprawdzić, czy biblioteka ma interesującą ją publikację, zanim
założy konto. Korzysta głównie z telefonu i oczekuje prostego wyszukiwania.

Potrzeby:

- katalog bez logowania;
- czytelne szczegóły publikacji;
- dostępna rejestracja i logowanie;
- brak mylącej obietnicy samodzielnego wypożyczenia.

### 1.2 Piotr — czytelnik

Piotr ma konto READER. Bibliotekarz przypisał mu publikację na tydzień. Piotr
chce sprawdzić termin zwrotu, pobrać PDF oraz później odnaleźć rekord w historii.

Potrzeby:

- sesja odtwarzana po odświeżeniu strony;
- własna półka i historia;
- jednoznaczny status ACTIVE, RETURNED albo EXPIRED;
- bezpieczne pobranie PDF;
- informacja o wycofaniu publikacji bez utraty aktywnego dostępu.

### 1.3 Anna — bibliotekarka

Anna ma konto LIBRARIAN dostarczone przez proces administracyjny poza publiczną
rejestracją. Utrzymuje katalog, wyszukuje czytelników i ręcznie tworzy
wypożyczenia.

Potrzeby:

- szybkie wyszukiwanie czytelnika i publikacji;
- walidacja dat przed zapisem;
- ochrona przed równoczesnym duplikatem;
- lista bieżących i historycznych wypożyczeń;
- możliwość wcześniejszego zakończenia aktywnego wypożyczenia;
- brak uprawnień do niepotrzebnych mutacji kont czytelników.

## 2. Role

| Rola | Znaczenie |
|---|---|
| READER | samodzielnie zarejestrowany czytelnik |
| LIBRARIAN | bibliotekarz zarządzający katalogiem i wypożyczeniami |

Nie istnieje rola ADMINISTRATOR w MVP. Publiczne API nigdy nie przyjmuje roli
przy rejestracji.

## 3. User stories

Wszystkie historie mają status PLANNED i nie implikują istnienia kodu.

| ID | Historia | Zakres |
|---|---|---|
| US-001 | Jako gość chcę zarejestrować konto czytelnika | MVP |
| US-002 | Jako użytkownik chcę się zalogować i odtworzyć sesję po odświeżeniu | MVP |
| US-003 | Jako użytkownik chcę wylogować się ze skutkiem po stronie serwera | MVP |
| US-004 | Jako gość chcę przeglądać opublikowane publikacje | MVP |
| US-005 | Jako gość chcę wyszukiwać, filtrować i sortować katalog | MVP |
| US-006 | Jako gość chcę zobaczyć szczegóły publikacji | MVP |
| US-007 | Jako czytelnik chcę zobaczyć wszystkie własne wypożyczenia | MVP |
| US-008 | Jako czytelnik chcę rozróżnić aktywną półkę od historii | MVP |
| US-009 | Jako czytelnik chcę znać daty i efektywny status wypożyczenia | MVP |
| US-010 | Jako czytelnik chcę pobrać PDF podczas aktywnego wypożyczenia | MVP |
| US-011 | Jako czytelnik chcę widzieć, że publikacja została wycofana | MVP |
| US-012 | Jako bibliotekarz chcę wyszukiwać czytelników | MVP |
| US-013 | Jako bibliotekarz chcę przeglądać dane i wypożyczenia czytelnika | MVP |
| US-014 | Jako bibliotekarz chcę przeglądać wszystkie wypożyczenia | MVP |
| US-015 | Jako bibliotekarz chcę ręcznie utworzyć wypożyczenie | MVP |
| US-016 | Jako bibliotekarz chcę otrzymać walidację niepoprawnych dat | MVP |
| US-017 | Jako bibliotekarz chcę uniknąć drugiego aktywnego wypożyczenia tej samej pary | MVP |
| US-018 | Jako bibliotekarz chcę wcześniej zakończyć aktywne wypożyczenie | MVP |
| US-019 | Jako bibliotekarz chcę zarządzać autorami i kategoriami | MVP |
| US-020 | Jako bibliotekarz chcę tworzyć i edytować publikacje | MVP |
| US-021 | Jako bibliotekarz chcę dodać jeden plik PDF | MVP |
| US-022 | Jako bibliotekarz chcę opublikować kompletną publikację | MVP |
| US-023 | Jako bibliotekarz chcę wycofać publikację bez kończenia wypożyczeń | MVP |
| US-024 | Jako zespół chcemy audytować krytyczne zmiany | MVP |
| US-025 | Jako operator chcę rozróżnić liveness i readiness | MVP |

### Historie jawnie poza MVP

- czytelnik inicjuje wypożyczenie;
- bibliotekarz akceptuje wniosek lub rezerwację;
- system zarządza kolejką i liczbą licencji;
- bibliotekarz przedłuża wypożyczenie;
- system uruchamia zaplanowane wypożyczenie;
- bibliotekarz tworzy, edytuje lub dezaktywuje konto czytelnika;
- administrator zarządza kontami bibliotekarzy;
- czytelnik korzysta z EPUB, czytnika online albo DRM.

## 4. Główne przypadki użycia

### UC-001 — rejestracja czytelnika

**Aktor:** gość.

**Warunki początkowe:** adres e-mail nie jest zajęty.

**Przebieg podstawowy:**

1. Gość podaje e-mail, hasło i opcjonalną nazwę wyświetlaną.
2. Backend normalizuje i waliduje dane.
3. Backend zawsze przypisuje rolę READER.
4. Konto i pierwsza sesja powstają atomowo.
5. Użytkownik trafia do katalogu jako zalogowany czytelnik.

**Alternatywy:** błędne dane zwracają błędy polowe; zajęty adres zwraca neutralny
konflikt; pole roli jest odrzucane jako niedozwolone.

### UC-002 — przeglądanie katalogu

**Aktor:** gość lub zalogowany użytkownik.

**Przebieg podstawowy:**

1. Użytkownik otwiera katalog.
2. System zwraca wyłącznie PUBLISHED.
3. Użytkownik stosuje wyszukiwanie, filtry, sortowanie i paginację.
4. Parametry zastosowane są zapisane w URL.
5. Użytkownik otwiera szczegóły.

Katalog nie pokazuje ceny, dostępności licencyjnej ani przycisku Wypożycz.

### UC-003 — wyszukanie czytelnika

**Aktor:** LIBRARIAN.

1. Bibliotekarz otwiera listę czytelników.
2. Wyszukuje po e-mailu albo nazwie wyświetlanej.
3. Otwiera szczegóły konta.
4. Widzi podstawowe dane oraz paginowaną historię wypożyczeń.

Nie widzi hasha hasła, tokenów ani danych sesji i nie ma akcji mutującej konto.

### UC-004 — ręczne utworzenie wypożyczenia

**Aktor:** LIBRARIAN.

**Warunki początkowe:**

- czytelnik istnieje i ma rolę READER;
- publikacja ma status PUBLISHED i dostępny PDF;
- nie istnieje efektywnie ACTIVE dla tej samej pary.

**Przebieg podstawowy:**

1. Bibliotekarz wybiera czytelnika i publikację.
2. Podaje startAt oraz dueAt.
3. Backend ustala jedną bieżącą chwilę now dla całej operacji.
4. Waliduje startAt <= now, dueAt > now i dueAt > startAt.
5. W transakcji ponownie sprawdza publikację i aktywny duplikat.
6. Zapisuje stan ACTIVE oraz createdById bibliotekarza.
7. Zapisuje zdarzenie audytowe.
8. Zwraca rekord ze statusem efektywnym ACTIVE.

**Alternatywy:**

- niepoprawne daty: 400 VALIDATION_ERROR;
- brak czytelnika albo publikacji: 404 NOT_FOUND;
- nieopublikowana publikacja, brak PDF albo aktywny duplikat: 409 CONFLICT;
- wyścig dwóch żądań: dokładnie jedno kończy się sukcesem.

### UC-005 — pobranie PDF

**Aktor:** READER.

1. Czytelnik wybiera własne wypożyczenie.
2. Backend ustala właściciela z sesji.
3. Ponownie wylicza status z zapisanego stanu i dueAt.
4. Dla ACTIVE sprawdza prywatny plik i wydaje PDF.
5. Dla RETURNED albo EXPIRED blokuje pobranie.

Status WITHDRAWN publikacji nie blokuje istniejącego ACTIVE.

### UC-006 — wcześniejszy zwrot

**Aktor:** LIBRARIAN.

1. Bibliotekarz otwiera wypożyczenie.
2. Potwierdza wcześniejsze zakończenie.
3. Backend w transakcji blokuje rekord i ponownie wylicza status.
4. Tylko dla ACTIVE zapisuje stan RETURNED i returnedAt równy chwili operacji.
5. Zapisuje audyt i zwraca RETURNED.

RETURNED albo EXPIRED powoduje konflikt i nie zmienia rekordu.

### UC-007 — wygaśnięcie bez zadania w tle

**Aktor:** system domenowy podczas odczytu.

1. Rekord ma zapisany stan ACTIVE.
2. dueAt jest równe now albo wcześniejsze.
3. Funkcja domenowa zwraca EXPIRED.
4. Lista, szczegóły i endpoint PDF używają tego samego wyniku.
5. Zapisany rekord pozostaje ACTIVE; cron nie istnieje.

### UC-008 — wycofanie publikacji

**Aktor:** LIBRARIAN.

1. Bibliotekarz potwierdza wycofanie PUBLISHED.
2. System zapisuje WITHDRAWN i audyt.
3. Publikacja znika z publicznego katalogu.
4. Tworzenie nowego wypożyczenia jest blokowane.
5. Istniejące ACTIVE pozostają dostępne do RETURNED albo dueAt.
6. Historia nadal pokazuje publikację i znacznik wycofania.

## 5. Macierz uprawnień

| Operacja | Gość | READER | LIBRARIAN |
|---|---:|---:|---:|
| Publiczny katalog | tak | tak | tak |
| Rejestracja READER | tak | niepotrzebne | niepotrzebne |
| Własny profil | nie | tak | tak |
| Własne wypożyczenia | nie | tak | nie dotyczy |
| Pobranie własnego aktywnego PDF | nie | tak | nie dotyczy |
| Lista czytelników | nie | nie | tak |
| Mutacja kont czytelników | nie | nie | nie |
| Utworzenie wypożyczenia | nie | nie | tak |
| Wcześniejszy zwrot | nie | nie | tak |
| Zarządzanie katalogiem i PDF | nie | nie | tak |

Autoryzacja interfejsu jest wyłącznie ułatwieniem UX. Każdą granicę wymusza API.

## 6. Niezmienne scenariusze negatywne

- READER próbuje wysłać rolę LIBRARIAN podczas rejestracji;
- READER otwiera cudze wypożyczenie;
- READER pobiera PDF przez identyfikator cudzego wypożyczenia;
- READER ponawia pobranie po RETURNED lub dueAt;
- LIBRARIAN tworzy wypożyczenie z przyszłym startAt albo nieprzyszłym dueAt;
- dwa żądania równocześnie tworzą tę samą aktywną parę;
- LIBRARIAN próbuje zwrócić EXPIRED;
- LIBRARIAN tworzy wypożyczenie WITHDRAWN;
- wycofanie publikacji próbuje zakończyć istniejące wypożyczenia;
- użytkownik próbuje poznać storageKey albo ścieżkę systemową.
