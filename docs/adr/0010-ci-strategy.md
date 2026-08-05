# ADR-0010: Strategia CI i required checks

## Status

Accepted with scope

## Stan greenfield

Nie istnieją workflow, skrypty jakości, branch protection ani automatyczny skan
sekretów. ADR opisuje wymagany kierunek, nie działający pipeline.

## Decyzja

Minimalny pipeline dla pull requestów powstaje w pierwszym zadaniu Sprintu 0.
Nie odkłada się CI do końcowego etapu. Pipeline rozwija się progresywnie razem z
rodzajami kodu, zależności i ryzyk wprowadzanymi przez kolejne zadania.

Każde zadanie kończy się osobnym PR-em zgodnie z ADR-0020. PR uruchamia wszystkie
kontrole dostępne dla jego zakresu. Nowy typ artefaktu, na przykład migracja,
frontend, storage PDF albo obraz kontenera, dodaje swoją najwęższą kontrolę w
tym samym PR-ze.

Docelowy pipeline dla pull requestów i głównej gałęzi:

1. minimalne uprawnienia i anulowanie poprzednich przebiegów;
2. zgodny runtime i deterministyczna instalacja;
3. format, typecheck i lint;
4. testy jednostkowe;
5. PostgreSQL integration wraz z concurrency;
6. test adaptera storage;
7. build;
8. clean-room migrations i seed;
9. smoke API i web;
10. E2E krytycznego przepływu;
11. skan sekretów i zależności;
12. build oraz skan obrazów produkcyjnych po ich utworzeniu.

Obowiązkowe kroki stają się required checks od chwili, gdy istnieją odpowiednie
skrypty i stabilne środowisko testowe. Brak jeszcze nieutworzonego kroku jest
oznaczany NOT_AVAILABLE z uzasadnieniem, a nie jako sukces.

Lokalny gate i pipeline używają tych samych skryptów źródłowych. PR nie może
zostać scalony przez ominięcie błędnego required checku.

## Zasady bezpieczeństwa

- contents:read jako domyślne uprawnienie;
- brak sekretów w workflow dla testów, jeśli wystarczają wartości efemeryczne;
- brak wypisywania tokenów, haseł i cookie;
- artefakty nie zawierają bazy ani PDF użytkowników;
- zależności akcji są przypięte do zweryfikowanych wersji;
- błędny test czasu nie może być naprawiany przez sleep.

## Zakres akceptacji

Zaakceptowane są progresywny model CI, obowiązkowy PR dla zadania oraz zasada
required checks. Dostawca CI, dokładne nazwy workflow i komend pozostają do
wyboru w S0-T01. Po implementacji wymagają dowodu, że pipeline odtwarza lokalny
gate bez rozbieżności z developmentem.

## Zależność procesowa

ADR-0020 określa przepływ właściciel zadania → lokalny gate → commit → push → PR
→ CI → review → merge. Ten ADR określa automatyczną część tego przepływu.
