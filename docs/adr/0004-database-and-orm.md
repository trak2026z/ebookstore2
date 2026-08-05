# ADR-0004: PostgreSQL i Prisma

## Status

Accepted

## Kontekst

Domena wymaga relacji, historii, constraints, transakcji, stabilnej paginacji i
ochrony przed współbieżnym utworzeniem aktywnego duplikatu.

## Decyzja

- PostgreSQL;
- Prisma z adapterem PostgreSQL;
- UUID;
- timestamptz dla chwil;
- wersjonowane migracje;
- jawne SQL constraints i indeksy, gdy ORM nie wyraża ich wystarczająco;
- transakcja SERIALIZABLE z ograniczonym retry dla tworzenia wypożyczenia;
- transakcyjna blokada rekordu przy wcześniejszym zwrocie.

Dokładne wersje PostgreSQL, Prisma i adaptera zostaną przypięte po sprawdzeniu
zgodności podczas inicjalizacji.

## Uzasadnienie współbieżności

Expired nie jest stanem zapisanym. Rekord po dueAt może nadal mieć storedStatus
ACTIVE, więc unikalny indeks na readerId, publicationId i storedStatus
blokowałby poprawne ponowne wypożyczenie.

Przypadek użycia czyta predykat:

~~~text
readerId = X
AND publicationId = Y
AND storedStatus = ACTIVE
AND dueAt > now
~~~

Transakcja SERIALIZABLE rozwiązuje wyścig dwóch pustych odczytów i insertów.
Błąd serializacji jest ponawiany ograniczoną liczbę razy, po czym mapowany na
kontrolowany konflikt lub błąd zależności.

## Konsekwencje

- test współbieżności musi działać na PostgreSQL, nie na mocku;
- każda migracja ma clean-room test;
- effectiveStatus pozostaje funkcją aplikacyjną i projekcją zapytania;
- rollback aplikacji nie oznacza automatycznego destrukcyjnego rollbacku danych;
- po implementacji schemat i migracje stają się technicznym źródłem prawdy.
