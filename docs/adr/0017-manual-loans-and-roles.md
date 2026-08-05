# ADR-0017: Role i ręczne wypożyczenia MVP

## Status

Accepted

## Kontekst

eBiblioteka ma być prostą aplikacją, w której pracownik ręcznie decyduje, komu
i na jaki czas udostępnia PDF.

Model nie powinien wprowadzać procesu wnioskowania, rezerwacji ani
administracyjnej hierarchii niepotrzebnej do demonstracji.

## Decyzja

### Role

- READER — czytelnik;
- LIBRARIAN — bibliotekarz.

Nie ma osobnej roli ADMINISTRATOR.

### Konta

- publiczna rejestracja zawsze tworzy READER;
- użytkownik nie wybiera i nie zmienia roli;
- pierwszy LIBRARIAN powstaje przez idempotentny seed z sekretem spoza repo;
- zarządzanie kontami bibliotekarzy jest poza MVP;
- LIBRARIAN tylko wyszukuje i odczytuje dane READER;
- tworzenie, edycja, reset hasła, blokowanie i usuwanie czytelnika są poza MVP.

### Wypożyczenie

- tworzy je wyłącznie LIBRARIAN;
- czytelnik nie ma akcji Wypożycz;
- bibliotekarz wybiera READER, PUBLISHED i podaje startAt oraz dueAt;
- przy tworzeniu obowiązuje startAt <= now, dueAt > now oraz dueAt > startAt;
- nowy rekord zapisuje ACTIVE i createdById;
- tej samej pary nie można wypożyczyć ponownie, gdy istnieje efektywnie ACTIVE;
- konflikt zwraca 409;
- po RETURNED albo EXPIRED można utworzyć kolejny historyczny rekord;
- wcześniejszy zwrot wykonuje wyłącznie LIBRARIAN;
- przedłużenie nie istnieje.

### Współbieżność

Brak aktywnego duplikatu jest sprawdzany w transakcji SERIALIZABLE z ograniczonym
retry. Nie używa się unikalnego indeksu na storedStatus, ponieważ wygasły rekord
pozostaje zapisany jako ACTIVE.

## Konsekwencje pozytywne

- mała liczba ról i ekranów;
- jednoznaczna odpowiedzialność bibliotekarza;
- brak zewnętrznych procesów akceptacji;
- historia wielu wypożyczeń;
- wartościowy dydaktycznie test czasu i współbieżności.

## Konsekwencje negatywne

- czytelnik musi skontaktować się z bibliotekarzem poza aplikacją;
- brak samoobsługi;
- brak zarządzania nieaktywnym kontem;
- brak limitu licencji pozwala wielu różnym czytelnikom wypożyczyć tę samą
  publikację równocześnie;
- operacyjny proces tworzenia kolejnych bibliotekarzy pozostaje poza MVP.

## Odrzucone warianty

- sklep i trwałe prawo po zakupie;
- rola ADMINISTRATOR;
- prośba czytelnika i akceptacja;
- rezerwacje oraz kolejka;
- przyszły start i status PENDING;
- liczba egzemplarzy lub licencji;
- automatyczne przydzielanie i przedłużanie.
