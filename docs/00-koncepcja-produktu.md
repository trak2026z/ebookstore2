# Koncepcja produktu — eBiblioteka

## 1. Metryka dokumentu

| Pole | Wartość |
|---|---|
| Produkt | eBiblioteka |
| Typ | dydaktyczny projekt greenfield aplikacji webowej |
| Status | APPROVED przed rozpoczęciem implementacji |
| Data decyzji bazowych | 2026-08-03 |
| Język i kontekst MVP | polski, środowisko demonstracyjne |
| Model udostępniania | ręczne wypożyczenia publikacji cyfrowych |

Dokument jest nadrzędnym opisem sensu produktu, reguł biznesowych i granic MVP.
Nie potwierdza istnienia kodu ani gotowości do użycia produkcyjnego.

## 2. Problem

Czytelnik potrzebuje prostego miejsca, w którym może znaleźć publikację i
zobaczyć publikacje udostępnione mu przez bibliotekę. Bibliotekarz potrzebuje
kontrolowanego sposobu przypisania publikacji konkretnemu czytelnikowi na
określony czas, bez ręcznego udostępniania publicznego odnośnika do pliku.

## 3. Wizja

eBiblioteka jest elektroniczną biblioteką PDF. Gość przegląda publiczny katalog,
czytelnik samodzielnie zakłada konto, a bibliotekarz ręcznie przypisuje mu
opublikowaną publikację na ustalony okres. Czytelnik pobiera PDF wyłącznie w
czasie efektywnie aktywnego wypożyczenia.

Najważniejsza obietnica produktu:

> Właściwy czytelnik może pobrać właściwą publikację tylko w czasie ważnego
> wypożyczenia, a historia nie znika po zwrocie, wygaśnięciu ani wycofaniu
> publikacji z katalogu.

## 4. Cele MVP

1. Udostępnić katalog bez konieczności zakładania konta.
2. Zapewnić rejestrację czytelnika i trwałą, unieważnialną sesję.
3. Pozwolić bibliotekarzowi wyszukać czytelnika i ręcznie utworzyć
   wypożyczenie.
4. Jednoznacznie wyliczać efektywny status wypożyczenia bez procesu
   harmonogramowanego.
5. Pokazywać czytelnikowi aktywne i historyczne wypożyczenia.
6. Chronić plik PDF przez sprawdzenie tożsamości, własności oraz czasu.
7. Pozwolić bibliotekarzowi zarządzać katalogiem i wcześniej zakończyć aktywne
   wypożyczenie.
8. Zachować spójność danych i audyt operacji krytycznych.

## 5. Kryteria sukcesu demonstracji

- przepływ rejestracja → utworzenie wypożyczenia przez bibliotekarza → Moje
  wypożyczenia → pobranie PDF działa bez ręcznej zmiany bazy;
- czytelnik nie może odczytać cudzego wypożyczenia ani pobrać cudzego PDF;
- po ręcznym zwrocie kolejne pobranie jest natychmiast blokowane;
- po osiągnięciu dueAt API zwraca EXPIRED i blokuje pobranie bez udziału crona;
- dwa równoczesne żądania nie tworzą dwóch aktywnych wypożyczeń tej samej
  publikacji dla tego samego czytelnika;
- wycofanie publikacji nie przerywa trwającego wypożyczenia;
- czytelnik widzi pełną historię swoich wypożyczeń;
- plik PDF nie jest publicznym zasobem statycznym;
- kluczowe reguły mają automatyczne testy pozytywne, negatywne i współbieżne.

## 6. Aktorzy i uprawnienia

### 6.1 Gość

Gość może:

- przeglądać, wyszukiwać, filtrować i sortować opublikowane publikacje;
- otwierać szczegóły opublikowanej publikacji;
- zarejestrować konto czytelnika;
- zalogować się.

Gość nie pobiera PDF i nie inicjuje wypożyczenia.

### 6.2 Czytelnik — READER

Czytelnik może:

- wykonywać działania gościa;
- odczytać swój profil;
- wyświetlać własne aktywne i historyczne wypożyczenia;
- pobrać PDF w ramach własnego efektywnie aktywnego wypożyczenia;
- wylogować się ze skutkiem po stronie serwera.

Czytelnik nie może utworzyć, przedłużyć, zwrócić ani zmienić wypożyczenia. Nie
może wybrać ani zmienić swojej roli.

### 6.3 Bibliotekarz — LIBRARIAN

Bibliotekarz może:

- tworzyć i edytować autorów, kategorie oraz publikacje;
- dodawać jeden plik PDF do publikacji;
- publikować i wycofywać publikacje;
- wyszukiwać czytelników i przeglądać ich podstawowe dane;
- przeglądać aktywne i historyczne wypożyczenia czytelnika;
- ręcznie tworzyć wypożyczenia;
- wcześniej kończyć efektywnie aktywne wypożyczenia.

Bibliotekarz nie tworzy kont czytelników, nie edytuje ich danych, nie resetuje
haseł, nie dezaktywuje ani nie usuwa kont. Nie zarządza kontami innych
bibliotekarzy.

## 7. Zakres funkcjonalny MVP

### 7.1 Katalog

- lista wyłącznie opublikowanych publikacji;
- wyszukiwanie po tytule;
- filtrowanie po autorze i kategorii;
- sortowanie i paginacja;
- szczegóły: tytuł, opis, autorzy, kategorie, ISBN i informacja o PDF;
- okładka albo dostępny placeholder;
- stany loading, empty, error i success.

### 7.2 Konto i sesja

- publiczna rejestracja zawsze z rolą READER;
- logowanie i odczyt profilu;
- bezpieczne haszowanie haseł;
- krótko żyjący token dostępowy w pamięci klienta;
- rotowany token odświeżający w ciasteczku HttpOnly;
- serwerowa, unieważnialna sesja;
- wylogowanie unieważniające bieżącą sesję;
- pierwsze konto LIBRARIAN tworzone przez deterministyczny seed z sekretem
  dostarczonym poza repozytorium.

### 7.3 Zarządzanie katalogiem

- stany publikacji DRAFT, PUBLISHED i WITHDRAWN;
- co najmniej jeden autor i jedna kategoria przed publikacją;
- dokładnie jeden dostępny PDF przed publikacją;
- wycofanie zamiast destrukcyjnego usunięcia danych historycznych;
- audyt utworzenia, istotnej edycji, publikacji i wycofania.

### 7.4 Czytelnicy

- paginowana lista kont o roli READER;
- wyszukiwanie po e-mailu i nazwie wyświetlanej;
- podstawowe dane bez hasha hasła i danych sesji;
- szczegóły wraz z aktywnymi i historycznymi wypożyczeniami;
- brak mutacji kont czytelników przez bibliotekarza.

### 7.5 Ręczne wypożyczenie

Bibliotekarz wybiera czytelnika oraz opublikowaną publikację i podaje:

- startAt nie późniejsze niż chwila utworzenia;
- dueAt późniejsze niż chwila utworzenia;
- dueAt późniejsze niż startAt.

Nowy rekord zapisuje stan ACTIVE. Utworzenie jest odrzucane jako:

- błąd walidacji, gdy daty naruszają reguły;
- konflikt 409, gdy ten czytelnik ma już efektywnie aktywne wypożyczenie tej
  publikacji;
- konflikt, gdy publikacja nie jest opublikowana lub nie ma dostępnego PDF.

Po RETURNED albo efektywnym EXPIRED można utworzyć nowe, osobne wypożyczenie tej
samej publikacji. Wszystkie poprzednie rekordy pozostają w historii.

### 7.6 Status zapisany i efektywny

W bazie zapisywane są stany ACTIVE i RETURNED. EXPIRED jest statusem efektywnym,
wyliczanym przy każdym odczycie i każdej próbie pobrania:

1. jeżeli zapisany stan to RETURNED, wynik to RETURNED;
2. w przeciwnym razie, jeżeli dueAt jest równe bieżącej chwili albo ją
   poprzedza, wynik to EXPIRED;
3. w pozostałych przypadkach wynik to ACTIVE.

Nie istnieje cron, worker ani automatyczna aktualizacja rekordów do EXPIRED.

Bibliotekarz może oznaczyć wypożyczenie jako RETURNED tylko wtedy, gdy jego
efektywny status nadal wynosi ACTIVE. Operacja zapisuje returnedAt. RETURNED i
EXPIRED są stanami końcowymi.

### 7.7 Moje wypożyczenia

Czytelnik widzi:

- tytuł i podstawowe dane publikacji;
- efektywny status;
- startAt i dueAt;
- returnedAt, jeśli występuje;
- informację o wycofaniu publikacji;
- akcję pobrania tylko dla efektywnie aktywnego wypożyczenia.

RETURNED i EXPIRED pozostają widoczne w historii.

### 7.8 Dostęp do PDF

Pobranie przez czytelnika jest dozwolone wyłącznie, gdy:

- żądający jest właścicielem wypożyczenia;
- efektywny status wypożyczenia wynosi ACTIVE;
- publikacja ma dostępny prywatny plik PDF.

Zwykłe wycofanie publikacji nie wpływa na aktywne wypożyczenie. Po RETURNED lub
EXPIRED wszystkie kolejne pobrania są blokowane.

Świadome ograniczenie MVP: system nie może usunąć kopii PDF pobranej wcześniej
na urządzenie czytelnika. Czytnik online, streaming i DRM pozostają poza
zakresem.

## 8. Poza MVP

- koszyk, płatności, ceny, zamówienia i faktury;
- inicjowanie wypożyczenia przez czytelnika;
- zgłoszenia, zatwierdzanie, rezerwacje i kolejki oczekujących;
- liczba licencji lub egzemplarzy i automatyczne reguły dostępności;
- planowane wypożyczenia rozpoczynające się w przyszłości;
- przedłużenia i automatyczne odnawianie;
- harmonogramowane zadania wygaszające;
- osobna rola administratora;
- tworzenie i edycja czytelników przez bibliotekarza;
- zarządzanie kontami bibliotekarzy;
- dezaktywacja, usuwanie kont i reset hasła przez bibliotekarza;
- EPUB, czytnik online, streaming, DRM i aplikacje natywne;
- natychmiastowa blokada aktywnych wypożyczeń z powodów prawnych;
- recenzje, rekomendacje i funkcje społecznościowe;
- gotowość do obsługi realnej biblioteki bez osobnej analizy prawnej i
  bezpieczeństwa.

## 9. Reguły biznesowe

### BR-001 — role

Publiczna rejestracja zawsze tworzy READER. Rolę LIBRARIAN można nadać wyłącznie
poza publicznym przepływem; pierwsze konto pochodzi z seedu.

### BR-002 — wyłączność tworzenia

Wypożyczenie tworzy wyłącznie uwierzytelniony LIBRARIAN. ReaderId i
publicationId są walidowane po stronie backendu.

### BR-003 — daty

Przy utworzeniu obowiązuje startAt <= now, dueAt > now oraz dueAt > startAt.
Porównania dotyczą chwil w UTC; interfejs prezentuje czas w lokalnej strefie
użytkownika.

### BR-004 — status efektywny

EXPIRED wynika z dueAt, a nie z trwałej aktualizacji rekordu. Każdy odczyt i
każde pobranie wykonują ponowne wyliczenie.

### BR-005 — brak równoczesnego duplikatu

Jedna para czytelnik–publikacja może mieć najwyżej jedno efektywnie aktywne
wypożyczenie. Reguła musi być odporna na równoczesne żądania.

### BR-006 — wcześniejszy zwrot

Tylko LIBRARIAN może zmienić zapisany stan ACTIVE na RETURNED. Operacja jest
dozwolona wyłącznie przed dueAt i zapisuje returnedAt.

### BR-007 — historia

Rekordów wypożyczeń nie nadpisuje się nowym wypożyczeniem i nie usuwa się
fizycznie w zwykłej administracji.

### BR-008 — wycofanie publikacji

WITHDRAWN ukrywa publikację z katalogu i blokuje nowe wypożyczenia. Nie kończy
aktywnych wypożyczeń i nie blokuje ich PDF przed dueAt lub zwrotem.

### BR-009 — własność

Czytelnik odczytuje tylko wypożyczenia wynikające z jego uwierzytelnionej sesji.
Backend nie ufa readerId przesłanemu przez frontend czytelnika.

### BR-010 — jeden PDF

Publikacja ma w MVP najwyżej jeden bieżący plik dystrybucyjny typu PDF. Klucz
storage i ścieżka systemowa nigdy nie są publicznym kontraktem.

## 10. Główne przepływy

### 10.1 Udostępnienie publikacji

~~~text
czytelnik rejestruje konto
→ bibliotekarz wyszukuje czytelnika
→ wybiera opublikowaną publikację
→ ustawia startAt i dueAt
→ backend waliduje daty i brak aktywnego duplikatu
→ powstaje wypożyczenie ze stanem zapisanym ACTIVE
→ czytelnik widzi je w Moich wypożyczeniach
→ czytelnik pobiera PDF przed dueAt
~~~

### 10.2 Wcześniejszy zwrot

~~~text
bibliotekarz otwiera efektywnie aktywne wypożyczenie
→ potwierdza zakończenie
→ backend ponownie sprawdza dueAt
→ zapisuje RETURNED i returnedAt
→ kolejne pobrania są blokowane
~~~

### 10.3 Wygaśnięcie

~~~text
dueAt <= teraz
→ bez aktualizacji w tle efektywny status staje się EXPIRED
→ API zwraca EXPIRED
→ pobranie PDF jest blokowane
→ historia pozostaje widoczna
~~~

## 11. Bezpieczeństwo i prywatność

- hasła, tokeny, ciasteczka i klucze storage nie trafiają do logów;
- wszystkie dane wejściowe są walidowane na backendzie;
- role są sprawdzane na backendzie, niezależnie od widoczności UI;
- endpoint czytelnika ustala właściciela z sesji;
- dostęp do PDF zawsze ponownie wylicza efektywny status;
- chronione zasoby mają testy IDOR;
- PDF pozostaje w prywatnym storage i jest wydawany przez kontrolowany endpoint;
- upload przyjmuje wyłącznie zadeklarowany i zweryfikowany typ PDF oraz
  ograniczony rozmiar;
- logowanie i rejestracja podlegają ograniczeniu częstotliwości;
- endpointy oparte na cookie mają ochronę CSRF;
- zdarzenia audytowe minimalizują dane osobowe;
- projekt demonstracyjny nie jest automatycznie zgodny z RODO.

## 12. Wymagania jakościowe produktu

- interfejs dąży do zgodności z WCAG 2.2 AA w zdefiniowanym zakresie audytu;
- wszystkie podstawowe przepływy są obsługiwalne klawiaturą;
- formularze mają etykiety, błędy polowe i zarządzanie fokusem;
- katalog, czytelnicy i wypożyczenia są stronicowane;
- błędy mają stabilny kod i requestId, bez szczegółów wewnętrznych;
- liveness procesu jest oddzielony od readiness zależności;
- reguły dat, statusu, duplikatu, własności i wycofania mają testy automatyczne;
- środowiska rozdzielają sekrety od kodu i używają minimalnych uprawnień;
- budżety wydajności są mierzone w zdefiniowanym środowisku referencyjnym, a nie
  deklarowane na podstawie pojedynczego uruchomienia.

## 13. Ryzyka

| Ryzyko | Skutek | Ograniczenie |
|---|---|---|
| próba pobrania po terminie | nieuprawniony dostęp | wyliczenie statusu przy każdym pobraniu |
| dwa równoczesne utworzenia | podwójne aktywne wypożyczenie | transakcja, retry i test współbieżności |
| IDOR | ujawnienie cudzego PDF lub historii | właściciel z sesji i negatywne testy HTTP |
| publiczny storage | obejście kontroli wypożyczenia | prywatny storage i kontrolowany endpoint |
| mylenie stanu zapisanego z efektywnym | błędne raporty i dostęp | jedna funkcja domenowa używana przez API i guard pliku |
| wycofanie kończy wypożyczenia | złamanie ustalonej reguły | osobny status publikacji i test regresyjny |
| pobrany PDF pozostaje na urządzeniu | brak pełnej kontroli po terminie | jawne ograniczenie MVP; brak obietnicy DRM |
| dane demonstracyjne trafią do realnego użycia | ryzyko prywatności i prawne | fikcyjne dane oraz osobna analiza przed produkcją |

## 14. Słownik

| Pojęcie | Znaczenie |
|---|---|
| publikacja | pozycja katalogowa udostępniana jako jeden PDF |
| wypożyczenie | historyczny rekord przypisania publikacji czytelnikowi na okres |
| stan zapisany | ACTIVE albo RETURNED przechowywany w bazie |
| status efektywny | ACTIVE, RETURNED albo EXPIRED zwracany przez domenę i API |
| wycofanie | ukrycie publikacji i blokada nowych wypożyczeń bez zakończenia trwających |
| Moje wypożyczenia | półka oraz historia wypożyczeń zalogowanego czytelnika |
| prywatny storage | miejsce, którego klucze i pliki nie są publicznie routowane |

## 15. Decyzje z dialogu wymagań

Interesariusz zatwierdził:

1. prostą eBibliotekę zamiast księgarni;
2. role READER i LIBRARIAN bez osobnego administratora;
3. samodzielną rejestrację czytelnika i bibliotekarza tworzonego przez seed;
4. ręczne tworzenie wypożyczeń wyłącznie przez bibliotekarza;
5. brak przyszłego startAt oraz wymóg przyszłego dueAt;
6. zapisany ACTIVE/RETURNED i wyliczany EXPIRED bez crona;
7. brak równoczesnego duplikatu dla pary czytelnik–publikacja;
8. historię wszystkich kolejnych wypożyczeń;
9. jeden prywatny PDF i blokadę kolejnych pobrań po końcu wypożyczenia;
10. świadome ograniczenie dotyczące wcześniej pobranej kopii;
11. zachowanie aktywnego wypożyczenia po wycofaniu publikacji;
12. wyłącznie odczytowe zarządzanie kontami czytelników w MVP.

Decyzje rozwijają ADR-0017, ADR-0018 i ADR-0019.
