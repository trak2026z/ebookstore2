# Rejestr ADR

## 1. Statusy

- Accepted — decyzja obowiązuje; w greenfieldzie nie oznacza implementacji;
- Accepted with scope — decyzja obowiązuje tylko w opisanym zakresie;
- Proposed — propozycja przed zatwierdzeniem lub wdrożeniem;
- Superseded — decyzja historyczna zastąpiona nowszym modelem;
- Rejected — rozważona i odrzucona.

Stan kodu opisują statusy PLANNED, IMPLEMENTED i VERIFIED, a nie status ADR.

## 2. Rejestr

| ADR | Tytuł | Status |
|---|---|---|
| 0001 | Monorepo npm workspaces | Accepted |
| 0002 | Frontend React i Vite | Accepted |
| 0003 | Backend NestJS | Accepted |
| 0004 | PostgreSQL i Prisma | Accepted |
| 0005 | Rotowana i unieważnialna sesja | Accepted |
| 0006 | REST i wspólne kontrakty | Accepted |
| 0007 | Prywatny storage PDF | Accepted |
| 0008 | Strategia testów | Accepted |
| 0009 | Docker Compose development | Accepted |
| 0010 | CI i required checks | Accepted with scope |
| 0013 | Audyt zdarzeń | Accepted with scope |
| 0014 | Model błędów API | Accepted |
| 0017 | Role i ręczne wypożyczenia MVP | Accepted |
| 0018 | Efektywny status wypożyczenia bez crona | Accepted |
| 0019 | Wycofanie publikacji i dostęp do PDF | Accepted |
| 0020 | Sprinty dydaktyczne i gate zadania przez Pull Request | Accepted |

Numery 0011, 0012, 0015 i 0016 nie są ponownie używane. Przed rozpoczęciem
implementacji usunięto spod tych numerów dokumenty odziedziczone po odrzuconej
koncepcji e-księgarni; nie opisywały decyzji obowiązujących w eBibliotece.

## 3. Reguła zmiany

ADR otrzymuje nowy numer, gdy zmienia obowiązującą decyzję przekrojową. Po
rozpoczęciu implementacji zastąpiony dokument pozostaje w repozytorium ze
statusem Superseded i odnośnikiem do następcy. Numer usuniętego ADR-u nie jest
ponownie wykorzystywany.

Przed implementacją dopuszczalna jest korekta technicznego szczegółu w
zaakceptowanym ADR, o ile nie zmienia sensu decyzji i zostanie jawnie opisana.

## 4. Najważniejsze zależności

~~~text
ADR-0017 role i ręczne wypożyczenie
  ├─ ADR-0018 status czasu bez crona
  ├─ ADR-0019 wycofanie i prawo do PDF
  ├─ ADR-0004 transakcje PostgreSQL
  ├─ ADR-0005 sesja i role
  ├─ ADR-0007 prywatny storage
  ├─ ADR-0008 testy czasu, IDOR i współbieżności
  └─ ADR-0013 audyt utworzenia i zwrotu

ADR-0020 sprinty dydaktyczne i gate zadania
  ├─ ADR-0008 testy właściwe dla zmiany
  ├─ ADR-0010 progresywny CI i required checks
  └─ plan implementacji zadanie → commit → push → PR → merge
~~~
