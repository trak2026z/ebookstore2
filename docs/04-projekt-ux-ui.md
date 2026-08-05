# Projekt UX i UI

## 1. Zasady

- mobile first;
- semantyczny HTML i obsługa klawiatury;
- jawne stany loading, empty, error i success;
- rola oraz własność są egzekwowane przez API;
- status nie jest przekazywany wyłącznie kolorem;
- operacja wcześniejszego zwrotu wymaga potwierdzenia;
- interfejs nie pokazuje przycisku Wypożycz czytelnikowi;
- komunikaty nie zawierają sekretów, identyfikatorów storage ani ścieżek;
- daty są prezentowane w lokalnej strefie, a kontrakt przesyła chwile w UTC.

## 2. Architektura informacji

### Nawigacja publiczna

- Katalog;
- Logowanie;
- Rejestracja.

### Nawigacja READER

- Katalog;
- Moje wypożyczenia;
- Profil;
- Wyloguj.

### Nawigacja LIBRARIAN

- Katalog;
- Czytelnicy;
- Wypożyczenia;
- Publikacje;
- Autorzy;
- Kategorie;
- Profil;
- Wyloguj.

## 3. Planowane trasy SPA

| Trasa | Widok | Dostęp |
|---|---|---|
| / | katalog | publiczny |
| /publications/:slug | szczegóły publikacji | publiczny dla PUBLISHED |
| /login | logowanie | publiczny |
| /register | rejestracja READER | publiczny |
| /profile | profil | uwierzytelniony |
| /my-loans | półka i historia | READER |
| /my-loans/:id | szczegóły własnego wypożyczenia | READER |
| /librarian/readers | lista czytelników | LIBRARIAN |
| /librarian/readers/:id | czytelnik i jego wypożyczenia | LIBRARIAN |
| /librarian/loans | lista wypożyczeń | LIBRARIAN |
| /librarian/loans/new | ręczne wypożyczenie | LIBRARIAN |
| /librarian/loans/:id | szczegóły i wcześniejszy zwrot | LIBRARIAN |
| /librarian/publications | zarządzanie publikacjami | LIBRARIAN |
| /librarian/publications/new | nowa publikacja | LIBRARIAN |
| /librarian/publications/:id | edycja publikacji i PDF | LIBRARIAN |
| /librarian/authors | autorzy | LIBRARIAN |
| /librarian/categories | kategorie | LIBRARIAN |
| pozostałe | 404 | publiczny |

Wewnętrzna nawigacja SPA zachowuje query list przy przechodzeniu do szczegółów.
Bezpośrednie otwarcie chronionej trasy czeka na zakończenie inicjalizacji sesji,
zanim zdecyduje o przekierowaniu.

## 4. Layout

- skip link do main;
- header z marką eBiblioteka, nawigacją i stanem konta;
- main z jednoznacznym nagłówkiem pierwszego poziomu;
- footer z informacją o demonstracyjnym charakterze aplikacji;
- ograniczona szerokość treści;
- widoczny fokus;
- responsywne karty i formularze;
- tabele bibliotekarza z poziomym przewijaniem lub wariantem kart na małym
  ekranie.

## 5. Katalog

### Elementy

- krótki opis biblioteki;
- wyszukiwanie po tytule;
- filtr autora;
- filtr kategorii;
- sortowanie po dacie publikacji albo tytule;
- akcje Zastosuj i Wyczyść;
- lista kart;
- paginacja;
- retry.

Zastosowane filtry i strona znajdują się w query URL. Wpisywanie do formularza
nie wysyła żądania do chwili użycia Zastosuj. Awaria słownika autorów lub
kategorii nie blokuje samej listy publikacji.

Karta zawiera okładkę, tytuł, autorów i odnośnik do szczegółów. Nie zawiera
ceny, liczby egzemplarzy, terminu ani akcji Wypożycz.

## 6. Szczegóły publikacji

Widok przedstawia:

- okładkę lub placeholder;
- tytuł;
- opis;
- autorów;
- kategorie;
- ISBN;
- informację Format: PDF;
- powrót z zachowaniem filtrów;
- stany not found i error z retry.

Nawet zalogowany READER nie inicjuje tutaj wypożyczenia. Może przejść do Moich
wypożyczeń, ale tylko jeśli chce sprawdzić rekord już utworzony przez
bibliotekarza.

## 7. Rejestracja i logowanie

### Rejestracja

Pola:

- e-mail;
- opcjonalna nazwa wyświetlana;
- hasło;
- potwierdzenie hasła.

Interfejs nie zawiera pola roli. Po sukcesie konto ma rolę READER, powstaje
sesja, a użytkownik trafia do katalogu.

### Logowanie

Pola:

- e-mail;
- hasło.

W obu formularzach:

- etykiety są trwale powiązane z polami;
- błąd ma summary i błędy polowe;
- fokus trafia do pierwszego błędu;
- podwójne wysłanie jest blokowane;
- komunikat uwierzytelnienia nie ujawnia, czy konto istnieje;
- hasło jest czyszczone po błędzie.

## 8. Sesja i profil

- access token pozostaje w pamięci aplikacji;
- start aplikacji może odtworzyć sesję przez refresh cookie;
- inicjalizacja sesji jest odróżniona od stanu niezalogowanego;
- nieudana rotacja czyści stan i prowadzi do logowania;
- bezpieczny parametr powrotu może prowadzić wyłącznie do trasy same-origin;
- logout wywołuje backend i unieważnia sesję;
- profil jest tylko do odczytu w MVP.

## 9. Moje wypożyczenia

### Struktura

Widok ma dwie logiczne sekcje:

1. Aktywne — rekordy z efektywnym ACTIVE;
2. Historia — rekordy RETURNED i EXPIRED.

Każda karta lub wiersz pokazuje:

- tytuł i autora;
- status tekstowy;
- datę rozpoczęcia;
- termin zwrotu;
- datę wcześniejszego zwrotu, jeśli istnieje;
- znacznik Publikacja wycofana, jeśli status katalogowy to WITHDRAWN.

### Pobranie PDF

Przycisk Pobierz PDF jest dostępny tylko dla efektywnie ACTIVE. Akcja używa
uwierzytelnionego klienta API i pobiera blob bez ujawniania storageKey.

Interfejs informuje:

> Po zakończeniu wypożyczenia kolejne pobrania zostaną zablokowane. Pliku
> zapisanego wcześniej na urządzeniu system nie może automatycznie usunąć.

Jeżeli termin minął między renderem a kliknięciem, odpowiedź API ma pierwszeństwo
i UI aktualizuje rekord do EXPIRED.

## 10. Lista czytelników

Widok LIBRARIAN zawiera:

- wyszukiwanie po e-mailu lub nazwie;
- paginację;
- podstawowe kolumny: e-mail, displayName, data rejestracji;
- przejście do szczegółów;
- zachowany query URL.

Nie ma akcji dodania, edycji, dezaktywacji, usunięcia ani resetu hasła.

Szczegóły czytelnika pokazują:

- podstawowe dane;
- skrót aktywnych wypożyczeń;
- paginowaną historię;
- akcję Utwórz wypożyczenie z bezpiecznie przekazanym identyfikatorem.

## 11. Ręczne tworzenie wypożyczenia

Formularz zawiera:

- wyszukiwalny wybór czytelnika;
- wyszukiwalny wybór wyłącznie PUBLISHED;
- startAt, domyślnie bieżąca lokalna chwila;
- dueAt;
- podsumowanie przed zapisem.

UI sprawdza podstawowe relacje dat dla wygody, ale backend pozostaje źródłem
prawdy. Komunikaty rozróżniają:

- start w przyszłości;
- termin nieleżący w przyszłości;
- termin niepóźniejszy od startu;
- aktywne wypożyczenie tej samej publikacji;
- publikację wycofaną lub bez PDF;
- konflikt równoległego żądania.

Po sukcesie formularz przechodzi do szczegółów jednego utworzonego rekordu.

## 12. Szczegóły i wcześniejszy zwrot

Widok LIBRARIAN prezentuje czytelnika, publikację, twórcę, daty, stan zapisany i
status efektywny. Różnica między stanem zapisanym a efektywnym jest opisana
tekstem pomocniczym dla EXPIRED.

Akcja Zakończ wypożyczenie wcześniej:

- jest dostępna tylko dla aktualnie ACTIVE;
- wymaga potwierdzenia ze wskazaniem natychmiastowej blokady kolejnych pobrań;
- po sukcesie pokazuje RETURNED i returnedAt;
- dla wyścigu z dueAt odświeża rekord i pokazuje EXPIRED;
- nie jest dostępna dla RETURNED ani EXPIRED.

## 13. Zarządzanie publikacjami

Lista bibliotekarza obejmuje DRAFT, PUBLISHED i WITHDRAWN. Formularz publikacji
zarządza metadanymi, autorami, kategoriami, okładką i jednym PDF.

Przed publikacją ekran pokazuje checklistę kompletności. Wycofanie wymaga
potwierdzenia wyjaśniającego:

- pozycja zniknie z katalogu;
- nie będzie można tworzyć nowych wypożyczeń;
- istniejące aktywne wypożyczenia i ich dostęp do PDF pozostaną bez zmian.

Interfejs nie oferuje natychmiastowego odebrania aktywnego dostępu.

## 14. Stany i komunikaty

Każdy widok danych posiada:

- skeleton albo opisany loading;
- empty z właściwą następną czynnością;
- error z requestId i retry, jeśli operacja jest bezpieczna do ponowienia;
- success widoczny także dla technologii asystujących.

Statusy mają etykiety:

| Status | Etykieta |
|---|---|
| ACTIVE | Aktywne |
| RETURNED | Zwrócone wcześniej |
| EXPIRED | Wygasłe |
| DRAFT | Szkic |
| PUBLISHED | Opublikowana |
| WITHDRAWN | Wycofana |

## 15. Dostępność i responsywność

- kolejność fokusu odpowiada kolejności wizualnej;
- dialog potwierdzenia przechwytuje i oddaje fokus;
- błędy dat są powiązane z polami;
- status ma tekst i ikonę, nie tylko kolor;
- tabele mają podpisy i poprawne nagłówki;
- element pobrania ma dostępną nazwę z tytułem publikacji;
- daty zawierają pełny format i informację o strefie;
- układ działa od 320 px szerokości;
- preferencja ograniczenia animacji jest respektowana.

## 16. Scenariusze obowiązkowego testu UX

- katalog z wynikami, bez wyników i częściowym błędem słowników;
- rejestracja bez możliwości wyboru roli;
- odtworzenie sesji po odświeżeniu;
- pusta półka czytelnika;
- ACTIVE przechodzące do EXPIRED między odczytem a pobraniem;
- wycofana publikacja nadal dostępna w ACTIVE;
- próba zwrotu dokładnie po dueAt;
- aktywny duplikat zwracający 409;
- lista czytelników bez akcji mutujących konto;
- pełna obsługa klawiaturą głównego przepływu.
