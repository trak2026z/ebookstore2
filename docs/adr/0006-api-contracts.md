# ADR-0006: REST i wspólne kontrakty

## Status

Accepted

## Kontekst

SPA i API rozwijają się w jednym repozytorium, ale nie mogą dzielić modeli ORM
ani prywatnych pól.

## Decyzja

- REST pod /api/v1;
- pakiet contracts jako granica transportowa;
- JSON poza uploadem i odpowiedzią plikową PDF;
- jawne DTO request/response;
- allowlista body, query i sortowania;
- wspólny error envelope;
- RFC 3339 UTC dla chwil;
- osobne projekcje ReaderLoanResponse i LibrarianLoanDetails;
- status efektywny jest publiczny, storedStatus tylko w projekcji bibliotekarza;
- generowane OpenAPI jako artefakt tego samego kontraktu.

## Konsekwencje

- frontend nie importuje Prisma;
- storageKey, passwordHash, Session i pełny AuditEvent nie są kontraktami;
- zmiana semantyki ACTIVE, RETURNED albo EXPIRED wymaga aktualizacji producenta,
  konsumenta, testów i ADR;
- breaking change wymaga jawnej wersji lub okresu deprecjacji;
- OpenAPI nie zastępuje testu kontraktu.
