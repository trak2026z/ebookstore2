# ADR-0020: Sprinty dydaktyczne i gate zadania przez Pull Request

## Status

Accepted

## Kontekst

Projekt jest szkoleniowym greenfieldem. Każde zadanie wykonuje jedna osoba
wspomagana przez AI. Długość iteracji nie jest obecnie istotna, natomiast
istotne są mały zakres, sprawna implementacja, możliwość przeglądu i
powtarzalny dowód jakości.

Dotychczasowy plan opisywał etapy techniczne i jeden zbiorczy quality gate. Nie
określał rozmiaru zadania, odpowiedzialności za wynik ani obowiązkowego
przepływu commit–push–PR po każdym zadaniu. Umieszczał też pełne CI dopiero w
ostatnim etapie, co uniemożliwiałoby egzekwowanie bramek od początku projektu.

## Decyzja

### Sprint dydaktyczny

Plan używa sprintów dydaktycznych domykanych zakresem i dowodami, bez stałego
timeboxu. Jest to adaptacja szkoleniowa, a nie deklaracja stosowania pełnego
Scrum.

Każdy sprint ma:

- jeden cel możliwy do zademonstrowania;
- zależności i katalog zadań;
- gate integracyjny;
- wynik działający na głównej gałęzi.

Szczegółowe karty zadań są przygotowywane podczas refinementu przed rozpoczęciem
danego sprintu. Karta wskazuje powiązane wymagania, przypadki użycia i ADR-y.
Roadmapa całego projektu zachowuje tylko stabilne cele, wyniki i zależności.

### Jedna osoba i AI

Każde zadanie ma dokładnie jednego właściciela będącego człowiekiem. AI może
wspierać pracę, lecz:

- nie przejmuje odpowiedzialności;
- jego deklaracja nie jest dowodem wykonania testu;
- każda wygenerowana zmiana podlega przeglądowi właściciela;
- nie otrzymuje sekretów ani prawdziwych danych użytkowników.

### Jedno zadanie jako jeden Pull Request

Zadanie jest przyrostem o rozmiarze jednego możliwego do przeglądu PR-u. Może
zawierać kilka logicznych commitów, ale nie może wymagać scalenia niekompletnego
stanu. Drobne czynności są podzadaniami bez własnego PR-u.

Każde zadanie obowiązkowo przechodzi:

~~~text
implementacja i testy
→ lokalny quality gate
→ self-review diffu
→ logiczny commit
→ push gałęzi
→ Pull Request
→ CI
→ review
→ merge
→ zapis dowodów
~~~

Jeśli operacje zdalne wykonuje AI, push i utworzenie PR-u wymagają bieżącego,
jawnego potwierdzenia właściciela.

### Quality gate

Gate jest progresywny. Minimalne CI powstaje w pierwszym zadaniu bootstrapowym,
a każdy nowy rodzaj artefaktu dodaje właściwą kontrolę w tym samym PR-ze.

Brak jeszcze nieutworzonej kontroli oznacza NOT_AVAILABLE z uzasadnieniem, a nie
PASSED. PR nie jest scalany z błędnym required checkiem.

## Konsekwencje pozytywne

- jednoznaczna odpowiedzialność człowieka za pracę z AI;
- małe i możliwe do przejrzenia zmiany;
- historia każdego zadania w branchu, commitach i PR-ze;
- CI chroni projekt od pierwszego sprintu;
- szczegóły planu powstają dopiero, gdy są potrzebne;
- łatwe wskazanie dowodu zaliczenia zadania szkoleniowego.

## Konsekwencje negatywne

- każde zadanie ma koszt utworzenia gałęzi, PR-u i review;
- zbyt małe zadania spowodują nadmiar PR-ów;
- zbyt duże zadania utrudnią review i naprawę CI;
- praca jednej osoby może ograniczyć niezależność review;
- brak timeboxu wymaga dyscypliny, aby sprint nie rozszerzał się bez końca.

## Reguły ograniczające ryzyko

- zadanie za duże na jeden PR jest dzielone przed rozpoczęciem;
- nowe odkrycia trafiają do backlogu, a nie automatycznie do bieżącego zakresu;
- self-review i CI są obowiązkowe nawet bez dostępnego drugiego reviewera;
- reviewer lub mentor zatwierdza PR, jeśli przewiduje to organizacja kursu;
- gate sprintu wymaga demonstracji celu, nie tylko zamkniętych PR-ów;
- nie stosuje się bezpośredniego pushu do głównej gałęzi.

## Odrzucone warianty

- nazwanie dotychczasowych etapów sprintami bez zmiany struktury;
- szczegółowe rozpisanie wszystkich odległych zadań przed powstaniem kodu;
- osobny PR dla każdego technicznego podzadania;
- jeden duży PR na cały sprint;
- quality gate dopiero przed końcowym wydaniem;
- uznanie odpowiedzi AI za dowód przejścia testów.

## Zależności

- ADR-0008 — strategia testów;
- ADR-0010 — progresywny CI i required checks;
- ADR-0013 — audyt zdarzeń domenowych, niezależny od historii Git;
- plan sprintów — rozmiar zadań, gate'y i kolejność implementacji.
