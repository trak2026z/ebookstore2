# ADR-0018: Efektywny status wypożyczenia bez crona

## Status

Accepted

## Kontekst

Wypożyczenie ma zakończyć dostęp dokładnie po dueAt. Okresowe zadanie
aktualizujące status tworzyłoby opóźnienie, dodatkowy komponent i ryzyko, że
przeterminowany rekord nadal pozwoli pobrać PDF.

Jednocześnie interesariusz wymaga statusów ACTIVE, RETURNED i EXPIRED, przy czym
RETURNED i EXPIRED są końcowe.

## Decyzja

### Stan zapisany

LoanStoredStatus zawiera:

- ACTIVE;
- RETURNED.

Nowy rekord otrzymuje ACTIVE. Wcześniejszy zwrot zmienia go na RETURNED i
zapisuje returnedAt.

### Status efektywny

LoanEffectiveStatus jest wyliczany:

~~~text
if storedStatus == RETURNED:
  RETURNED
else if dueAt <= now:
  EXPIRED
else:
  ACTIVE
~~~

EXPIRED nie jest zapisywany.

### Jedna chwila

Każdy przypadek użycia pobiera Clock.now() raz. Ta sama wartość jest używana
przez:

- listy i szczegóły;
- filtrowanie;
- kontrolę aktywnego duplikatu;
- wcześniejszy zwrot;
- pobranie PDF.

### Zwrot

RETURNED można zapisać wyłącznie, jeśli efektywny status w chwili transakcji
wynosi ACTIVE. Po dueAt operacja zwraca 409 LOAN_NOT_ACTIVE i nie mutuje
rekordu.

## Konsekwencje pozytywne

- brak crona, workera i opóźnienia;
- pobranie po dueAt jest blokowane od pierwszego żądania;
- jedna reguła dla wszystkich projekcji;
- testy nie czekają na realny czas.

## Konsekwencje negatywne

- surowy rekord bazy może mieć storedStatus ACTIVE po dueAt;
- raporty i filtry muszą znać funkcję statusu;
- nie wolno interpretować samej kolumny jako bieżącego stanu biznesowego;
- zmiana definicji wymaga aktualizacji wszystkich projekcji i testów.

## Odrzucone warianty

- zapis EXPIRED przez cron;
- proces automatycznej aktualizacji przy dueAt;
- status PENDING;
- aktualizacja rekordu przy każdym odczycie;
- ręczne oznaczanie EXPIRED przez bibliotekarza.

## Wymagane dowody

- testy dokładnie przed, w chwili i po dueAt;
- test RETURNED przed i po dueAt;
- test API oraz PDF korzystających z tej samej funkcji;
- brak komponentu harmonogramowanego w architekturze.
