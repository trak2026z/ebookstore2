# Wymagania i backlog

## 1. Reguły dokumentu

Wszystkie wymagania mają status PLANNED, dopóki nie istnieją kod i powtarzalne
dowody. Kolumna Weryfikacja wskazuje planowany najwęższy dowód, a nie istniejący
test.

Priorytety:

- MUST — konieczne do MVP;
- SHOULD — wymagane jakościowo, lecz możliwe do domknięcia w sprincie
  utwardzającym;
- COULD — świadomie odłożone rozszerzenie.

## 2. Uwierzytelnianie i profil

| ID | Priorytet | Wymaganie | Weryfikacja |
|---|---|---|---|
| FR-AUTH-001 | MUST | Gość może zarejestrować konto | test HTTP i formularza |
| FR-AUTH-002 | MUST | Publiczna rejestracja zawsze nadaje READER | próba mass assignment roli |
| FR-AUTH-003 | MUST | E-mail jest normalizowany i unikalny bez rozróżniania wielkości liter | test integracyjny DB |
| FR-AUTH-004 | MUST | Hasło ma 12–128 znaków i jest bezpiecznie haszowane | test serwisu i brak jawnego hasła |
| FR-AUTH-005 | MUST | Użytkownik może się zalogować neutralnym błędem dla złych danych | test HTTP |
| FR-AUTH-006 | MUST | Sesja jest rotowana, odtwarzalna i unieważnialna | test rotacji i logoutu |
| FR-AUTH-007 | MUST | Access token nie trafia do trwałego storage przeglądarki | przegląd i test klienta |
| FR-AUTH-008 | MUST | Refresh token jest w cookie HttpOnly i w bazie występuje tylko jego bezpieczny odpowiednik | test integracyjny |
| FR-AUTH-009 | MUST | Logout unieważnia sesję po stronie serwera | test ponownego użycia |
| FR-AUTH-010 | MUST | Chronione endpointy sprawdzają aktualną sesję i rolę | test 401 i 403 |
| FR-USER-001 | MUST | Zalogowany użytkownik może odczytać własny profil | test własności |
| FR-USER-002 | MUST | Profil nie ujawnia hasha, tokenów ani danych sesji | test kontraktu |
| FR-USER-003 | MUST | Edycja profilu i reset hasła są poza MVP | brak tras i endpointów |

## 3. Publiczny katalog

| ID | Priorytet | Wymaganie | Weryfikacja |
|---|---|---|---|
| FR-PUB-001 | MUST | Publiczna lista zawiera wyłącznie PUBLISHED | test stanów publikacji |
| FR-PUB-002 | MUST | Lista jest stronicowana | limity query i kontrakt |
| FR-PUB-003 | MUST | Katalog wyszukuje po tytule | test zapytania |
| FR-PUB-004 | MUST | Katalog filtruje po autorze i kategorii | test kombinacji filtrów |
| FR-PUB-005 | MUST | Katalog sortuje według jawnej allowlisty | test odrzucenia pola |
| FR-PUB-006 | MUST | Szczegóły zawierają tytuł, opis, autorów, kategorie, ISBN i informację o PDF | test kontraktu |
| FR-PUB-007 | MUST | DRAFT, WITHDRAWN i nieistniejąca publikacja są publicznie nierozróżnialne | test 404 |
| FR-PUB-008 | MUST | Katalog nie pokazuje ceny, limitu licencji ani akcji wypożyczenia | test UI |
| FR-PUB-009 | SHOULD | Okładka ma placeholder i tekst alternatywny | test komponentu i audyt |

## 4. Zarządzanie publikacjami

| ID | Priorytet | Wymaganie | Weryfikacja |
|---|---|---|---|
| FR-CAT-001 | MUST | LIBRARIAN tworzy, przegląda i edytuje autorów oraz kategorie | test roli oraz operacji create/read/update |
| FR-CAT-002 | MUST | LIBRARIAN tworzy i edytuje DRAFT | test HTTP |
| FR-CAT-003 | MUST | Slug publikacji i ISBN są unikalne | constraints i konflikt |
| FR-CAT-004 | MUST | Publikacja może mieć wielu autorów i wiele kategorii | test relacji |
| FR-CAT-005 | MUST | Publikacja ma najwyżej jeden bieżący PDF | constraint i test uploadu |
| FR-CAT-006 | MUST | Publikacja wymaga tytułu, opisu, autora, kategorii i PDF przed PUBLISHED | test przejścia |
| FR-CAT-007 | MUST | Dozwolone przejścia to DRAFT→PUBLISHED i PUBLISHED→WITHDRAWN | test maszyny stanów |
| FR-CAT-008 | MUST | WITHDRAWN blokuje nowe wypożyczenia | test integracyjny |
| FR-CAT-009 | MUST | WITHDRAWN nie zmienia istniejących wypożyczeń | test regresyjny |
| FR-CAT-010 | MUST | Rekord powiązany z historią nie jest fizycznie usuwany | constraint i brak destrukcyjnej trasy |
| FR-CAT-011 | MUST | Istotne zmiany katalogu są audytowane | test AuditEvent |

## 5. Czytelnicy dla bibliotekarza

| ID | Priorytet | Wymaganie | Weryfikacja |
|---|---|---|---|
| FR-READER-001 | MUST | LIBRARIAN widzi stronicowaną listę wyłącznie READER | test roli i filtra |
| FR-READER-002 | MUST | Lista wyszukuje po e-mailu i displayName | test query |
| FR-READER-003 | MUST | Szczegóły pokazują podstawowe dane i wypożyczenia | test kontraktu |
| FR-READER-004 | MUST | Hash hasła, tokeny i sesje nie są publiczne | test kontraktu |
| FR-READER-005 | MUST | LIBRARIAN nie tworzy, nie edytuje, nie dezaktywuje i nie usuwa czytelnika | brak mutujących endpointów |
| FR-READER-006 | MUST | READER nie ma dostępu do listy czytelników | test 403 |

## 6. Wypożyczenia

| ID | Priorytet | Wymaganie | Weryfikacja |
|---|---|---|---|
| FR-LOAN-001 | MUST | Wypożyczenie tworzy wyłącznie LIBRARIAN | test 401/403 |
| FR-LOAN-002 | MUST | Czytelnik musi istnieć i mieć rolę READER | test 404/409 |
| FR-LOAN-003 | MUST | Publikacja musi być PUBLISHED i mieć dostępny PDF | test konfliktu |
| FR-LOAN-004 | MUST | startAt nie może być późniejsze niż jedna ustalona chwila now | test granic czasu |
| FR-LOAN-005 | MUST | dueAt musi być późniejsze niż now oraz startAt | test błędów polowych |
| FR-LOAN-006 | MUST | Nowy rekord zapisuje ACTIVE oraz twórcę LIBRARIAN | test DB |
| FR-LOAN-007 | MUST | Efektywny RETURNED ma pierwszeństwo przed dueAt | test funkcji domenowej |
| FR-LOAN-008 | MUST | Niezwrócony rekord z dueAt <= now ma efektywny EXPIRED | test zegara |
| FR-LOAN-009 | MUST | Pozostały rekord ma efektywny ACTIVE | test zegara |
| FR-LOAN-010 | MUST | EXPIRED nie jest zapisywany przez cron ani worker | przegląd architektury |
| FR-LOAN-011 | MUST | Ta sama para może mieć najwyżej jedno efektywnie ACTIVE | test integracyjny |
| FR-LOAN-012 | MUST | Aktywny duplikat zwraca 409 | test HTTP |
| FR-LOAN-013 | MUST | Dwa równoczesne utworzenia dają jeden sukces | test współbieżności |
| FR-LOAN-014 | MUST | Po RETURNED lub EXPIRED można utworzyć nowy rekord tej samej pary | test historii |
| FR-LOAN-015 | MUST | Tylko LIBRARIAN może wcześniej zakończyć wypożyczenie | test roli |
| FR-LOAN-016 | MUST | Zwrot jest dozwolony tylko dla efektywnie ACTIVE | test granicy dueAt |
| FR-LOAN-017 | MUST | Zwrot zapisuje RETURNED i returnedAt atomowo | test transakcyjny |
| FR-LOAN-018 | MUST | RETURNED i EXPIRED są końcowe | test niedozwolonej mutacji |
| FR-LOAN-019 | MUST | Historia zachowuje każde wypożyczenie jako osobny rekord | test wielokrotnego cyklu |
| FR-LOAN-020 | MUST | Wycofanie nie kończy ACTIVE | test regresyjny |

## 7. Moje wypożyczenia

| ID | Priorytet | Wymaganie | Weryfikacja |
|---|---|---|---|
| FR-MY-001 | MUST | READER widzi tylko własne wypożyczenia | test IDOR |
| FR-MY-002 | MUST | Lista zawiera aktywne i historyczne rekordy | test kontraktu |
| FR-MY-003 | MUST | Każdy odczyt zwraca efektywny status | test z kontrolowanym zegarem |
| FR-MY-004 | MUST | Widok pokazuje startAt, dueAt i opcjonalne returnedAt | test UI |
| FR-MY-005 | MUST | Wycofana publikacja pozostaje widoczna ze znacznikiem | test UI i API |
| FR-MY-006 | MUST | Akcja pobrania jest widoczna tylko dla ACTIVE | test komponentu |
| FR-MY-007 | MUST | Brak rekordów ma jawny pusty stan | test komponentu |

## 8. PDF

| ID | Priorytet | Wymaganie | Weryfikacja |
|---|---|---|---|
| FR-FILE-001 | MUST | MVP przyjmuje tylko PDF | test MIME, rozszerzenia i sygnatury |
| FR-FILE-002 | MUST | PDF jest przechowywany poza publicznymi zasobami web | test bezpośredniego URL |
| FR-FILE-003 | MUST | storageKey i ścieżka nie trafiają do API, logu ani UI | test kontraktu i redakcji |
| FR-FILE-004 | MUST | Pobranie czytelnika wymaga własnego efektywnie ACTIVE | test IDOR i czasu |
| FR-FILE-005 | MUST | RETURNED i EXPIRED blokują każde kolejne pobranie | test HTTP |
| FR-FILE-006 | MUST | WITHDRAWN nie blokuje PDF istniejącego ACTIVE | test regresyjny |
| FR-FILE-007 | MUST | Brak fizycznego pliku daje kontrolowany błąd bez ujawnienia ścieżki | test adaptera |
| FR-FILE-008 | MUST | Odpowiedź ustawia bezpieczny Content-Type, Content-Length i Content-Disposition | test nagłówków |
| FR-FILE-009 | SHOULD | Maksymalny rozmiar uploadu wynosi 25 MiB i jest egzekwowany przed zapisem | test graniczny |
| FR-FILE-010 | MUST | UI i dokumentacja wyjaśniają brak możliwości odebrania pobranej kopii | przegląd treści |

## 9. Błędy i audyt

| ID | Priorytet | Wymaganie | Weryfikacja |
|---|---|---|---|
| FR-ERROR-001 | MUST | Wszystkie błędy API mają code, message, requestId i opcjonalne details | test kontraktu |
| FR-ERROR-002 | MUST | 5xx nie ujawnia stack trace ani danych wewnętrznych | test filtra |
| FR-ERROR-003 | MUST | Brak i cudza własność są nierozróżnialne dla czytelnika | test IDOR |
| FR-ERROR-004 | MUST | Walidacja dat wskazuje właściwe pola | test DTO |
| FR-AUDIT-001 | MUST | Rejestracja, zdarzenia sesji, katalog, utworzenie i zwrot są audytowane | test integracyjny |
| FR-AUDIT-002 | MUST | Audyt zawiera actor, action, resource, occurredAt i requestId | test modelu |
| FR-AUDIT-003 | MUST | Audyt nie zawiera haseł, tokenów, cookie ani pełnych payloadów | test redakcji |
| FR-AUDIT-004 | SHOULD | Odmowy pobrania mogą być agregowane bez nadmiaru danych osobowych | przegląd modelu |

## 10. Bezpieczeństwo

| ID | Priorytet | Wymaganie | Weryfikacja |
|---|---|---|---|
| NFR-SEC-001 | MUST | Dane wejściowe są allowlistowane i walidowane na backendzie | test unknown fields |
| NFR-SEC-002 | MUST | Autoryzacja roli i własności działa niezależnie od UI | testy HTTP |
| NFR-SEC-003 | MUST | Sesje są rotowane i unieważnialne | test reuse i logout |
| NFR-SEC-004 | MUST | Cookie ma HttpOnly, odpowiednie SameSite, Secure w produkcji i ograniczoną ścieżkę | test konfiguracji |
| NFR-SEC-005 | MUST | Operacje cookie mają ochronę CSRF | test negatywny |
| NFR-SEC-006 | MUST | Logowanie i rejestracja podlegają rate limitingowi | test 429 |
| NFR-SEC-007 | MUST | CORS używa jawnej allowlisty albo same-origin | test konfiguracji |
| NFR-SEC-008 | MUST | Sekrety nie znajdują się w repozytorium ani obrazie | secret scan |
| NFR-SEC-009 | MUST | PDF jest odporny na traversal i unsafe symlink | test adaptera |
| NFR-SEC-010 | SHOULD | Nagłówki HTTP ograniczają sniffing i niebezpieczne osadzanie | test smoke |

## 11. Wydajność i niezawodność

Środowisko referencyjne musi zostać opisane przed pomiarem. Dla danych
demonstracyjnych około 20 publikacji planuje się:

| ID | Priorytet | Wymaganie | Weryfikacja |
|---|---|---|---|
| NFR-PERF-001 | MUST | Wszystkie listy są stronicowane, domyślnie 20 i maksymalnie 100 rekordów | test query |
| NFR-PERF-002 | SHOULD | p95 odpowiedzi JSON dla typowych list wynosi najwyżej 500 ms lokalnie, bez czasu startu kontenerów | powtarzalny benchmark |
| NFR-PERF-003 | SHOULD | Nagłówki poprawnego pobrania PDF zaczynają się w ciągu 1 s lokalnie, bez czasu transferu całego pliku | benchmark |
| NFR-PERF-004 | MUST | Krytyczne filtry i sortowanie mają uzasadnione indeksy | plan zapytania |
| NFR-PERF-005 | MUST | Błąd storage nie powoduje częściowej mutacji wypożyczenia | test awarii |
| NFR-PERF-006 | MUST | Tworzenie i zwrot używają jednej spójnej chwili now w operacji | test zegara |

Projekt demonstracyjny nie deklaruje produkcyjnego SLA.

## 12. Dostępność i UX

| ID | Priorytet | Wymaganie | Weryfikacja |
|---|---|---|---|
| NFR-A11Y-001 | SHOULD | Krytyczne ekrany przechodzą audyt WCAG 2.2 AA w ustalonym zakresie | audyt automatyczny i ręczny |
| NFR-A11Y-002 | MUST | Wszystkie podstawowe akcje działają klawiaturą | test keyboard-only |
| NFR-A11Y-003 | MUST | Formularze mają etykiety, błędy polowe i summary | test komponentu |
| NFR-A11Y-004 | MUST | Fokus jest widoczny i przenoszony po błędzie lub zmianie widoku | test interakcji |
| NFR-A11Y-005 | MUST | Widoki mają loading, empty, error i success | test komponentów |
| NFR-A11Y-006 | MUST | Status nie jest komunikowany wyłącznie kolorem | przegląd UI |
| NFR-A11Y-007 | MUST | Daty są prezentowane wraz ze strefą i jednoznaczną etykietą | test formatowania |

## 13. Utrzymywalność i testowanie

| ID | Priorytet | Wymaganie | Weryfikacja |
|---|---|---|---|
| NFR-MAINT-001 | MUST | Kod używa TypeScript strict bez nieuzasadnionego any | typecheck i review |
| NFR-MAINT-002 | MUST | Kontrolery delegują logikę czasu i dostępu do warstwy domenowej | test jednostkowy i review |
| NFR-MAINT-003 | MUST | Jedna funkcja ustala efektywny status dla list, szczegółów i PDF | test współdzielonego serwisu |
| NFR-MAINT-004 | MUST | Schemat zmieniają wyłącznie wersjonowane migracje | clean-room migration |
| NFR-MAINT-005 | MUST | Kontrakty API nie eksportują modeli ORM | typecheck kontraktów |
| NFR-MAINT-006 | MUST | Każde zadanie ma jednego ludzkiego właściciela wspomaganego przez AI i jeden PR | karta zadania oraz historia PR |
| NFR-MAINT-007 | MUST | Szczegółowa karta zadania powstaje w refinementcie przed jego sprintem i wskazuje powiązane FR, UC oraz ADR-y | przegląd Definition of Ready |
| NFR-TEST-001 | MUST | Reguły dat i statusu mają testy z kontrolowanym zegarem | unit |
| NFR-TEST-002 | MUST | Role i własność mają testy negatywne | HTTP integration |
| NFR-TEST-003 | MUST | Aktywny duplikat ma test współbieżności | PostgreSQL integration |
| NFR-TEST-004 | MUST | Zwrot i wycofanie mają testy transakcyjne | integration |
| NFR-TEST-005 | MUST | Główny przepływ ma powtarzalny E2E | E2E |
| NFR-TEST-006 | MUST | PDF ma testy typu, rozmiaru, traversal i nagłówków | integration |
| NFR-TEST-007 | MUST | Każde zadanie przechodzi local gate, commit, push, PR, CI i review przed VERIFIED | link do PR i wyniki checków |

## 14. Obserwowalność, uruchamianie i prywatność

| ID | Priorytet | Wymaganie | Weryfikacja |
|---|---|---|---|
| NFR-OBS-001 | MUST | Każde żądanie otrzymuje requestId zwracany także w błędzie | test middleware |
| NFR-OBS-002 | MUST | Logi są strukturalne i redagują dane wrażliwe | test loggera |
| NFR-OBS-003 | MUST | Liveness nie zależy od bazy, a readiness zależy | smoke |
| NFR-DEPLOY-001 | MUST | Development działa przez Docker Compose | clean-room smoke |
| NFR-DEPLOY-002 | MUST | Procesy aplikacyjne działają jako non-root | test kontenera |
| NFR-DEPLOY-003 | MUST | Konfiguracja pochodzi ze zmiennych środowiskowych | test startu |
| NFR-DEPLOY-004 | MUST | Przykładowa konfiguracja ma wyłącznie placeholdery | secret scan |
| NFR-PRIV-001 | MUST | Projekt używa fikcyjnych danych demonstracyjnych | przegląd seedu |
| NFR-PRIV-002 | MUST | Logi i audyt minimalizują e-mail oraz metadane dostępu | test redakcji |
| NFR-PRIV-003 | SHOULD | Retencja kont, sesji, wypożyczeń i audytu jest zatwierdzona przed realnym wdrożeniem | decyzja operacyjna |
| NFR-PRIV-004 | MUST | Dokumentacja nie przedstawia projektu jako automatycznie zgodnego z RODO | przegląd treści |

## 15. Krytyczny backlog po MVP

Elementy COULD, wymagające nowej analizy:

- proces resetu hasła i weryfikacja e-mail;
- zarządzanie kontami bibliotekarzy;
- dezaktywacja kont czytelników;
- prośby, rezerwacje i kolejki;
- liczba licencji i współdzielenie egzemplarzy;
- przedłużenia;
- planowanie przyszłych wypożyczeń;
- czytnik online, EPUB i DRM;
- procedura natychmiastowego odebrania aktywnego dostępu;
- antywirusowe skanowanie uploadów;
- produkcyjna retencja, backup i disaster recovery.
