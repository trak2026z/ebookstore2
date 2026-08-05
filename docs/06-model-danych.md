# Model danych

## 1. Źródło prawdy

Na etapie greenfield źródłem modelu pojęciowego są koncepcja produktu, ten
dokument oraz zaakceptowane ADR-y. Po implementacji technicznym źródłem prawdy
staną się wersjonowany schemat i migracje.

Nazwy tabel i typy są projektem logicznym, nie istniejącym schematem.

## 2. Enumy

### UserRole

- READER;
- LIBRARIAN.

### PublicationStatus

- DRAFT;
- PUBLISHED;
- WITHDRAWN.

### LoanStoredStatus

- ACTIVE;
- RETURNED.

### LoanEffectiveStatus

Typ domenowy i API, nie kolumna bazy:

- ACTIVE;
- RETURNED;
- EXPIRED.

## 3. Model relacji

~~~text
User 1 ── * Session
User(READER) 1 ── * Loan * ── 1 Publication
User(LIBRARIAN) 1 ── * Loan.createdBy
Publication * ── * Author
Publication * ── * Category
Publication 1 ── 0..1 PublicationPdf
User 1 ── * AuditEvent.actor
~~~

## 4. User

Tabela users.

| Pole | Typ logiczny | Reguła |
|---|---|---|
| id | UUID | klucz główny |
| email | varchar(320) | wymagane, unikalne po normalizacji |
| passwordHash | varchar(255) | wymagane, niepubliczne |
| displayName | varchar(120) | opcjonalne |
| role | UserRole | publiczna rejestracja zawsze READER |
| createdAt | timestamptz | wymagane |
| updatedAt | timestamptz | wymagane |

MVP nie zawiera isActive, deletedAt ani pól zarządzania kontem. Brak mutujących
operacji bibliotekarza na użytkowniku jest także ograniczeniem API.

Indeksy:

- unikalny znormalizowany e-mail;
- role + createdAt + id;
- wyszukiwanie e-mail/displayName odpowiednie do planu zapytań.

## 5. Session

Tabela sessions.

| Pole | Typ logiczny | Reguła |
|---|---|---|
| id | UUID | klucz główny |
| userId | UUID | FK users, wymagane |
| familyId | UUID | rodzina rotacji |
| currentTokenHash | varchar(255) | tylko bezpieczny odpowiednik tokenu |
| currentGeneration | integer | rośnie przy rotacji |
| expiresAt | timestamptz | wymagane |
| revokedAt | timestamptz | opcjonalne |
| lastUsedAt | timestamptz | opcjonalne |
| createdAt | timestamptz | wymagane |

Refresh token zawiera podpisane identyfikatory sesji i generacji oraz sekret
porównywany z hashem. Poprawnie podpisana starsza generacja pozwala wykryć
ponowne użycie i unieważnić rodzinę bez przechowywania jawnych tokenów.

## 6. Author

Tabela authors.

| Pole | Typ logiczny | Reguła |
|---|---|---|
| id | UUID | klucz główny |
| displayName | varchar(160) | wymagane |
| biography | text | opcjonalne |
| slug | varchar(180) | unikalne |
| createdAt | timestamptz | wymagane |
| updatedAt | timestamptz | wymagane |

## 7. Category

Tabela categories.

| Pole | Typ logiczny | Reguła |
|---|---|---|
| id | UUID | klucz główny |
| name | varchar(120) | wymagane |
| slug | varchar(140) | unikalne |
| description | text | opcjonalne |
| createdAt | timestamptz | wymagane |
| updatedAt | timestamptz | wymagane |

## 8. Publication

Tabela publications.

| Pole | Typ logiczny | Reguła |
|---|---|---|
| id | UUID | klucz główny |
| title | varchar(240) | wymagane |
| slug | varchar(260) | unikalne |
| isbn | varchar(40) | wymagane, unikalne |
| description | text | wymagane |
| status | PublicationStatus | domyślnie DRAFT |
| coverKey | varchar(512) | opcjonalne, niepubliczne |
| publishedAt | timestamptz | opcjonalne |
| withdrawnAt | timestamptz | opcjonalne |
| createdAt | timestamptz | wymagane |
| updatedAt | timestamptz | wymagane |

Reguły:

- DRAFT ma puste publishedAt i withdrawnAt;
- PUBLISHED ma publishedAt i puste withdrawnAt;
- WITHDRAWN zachowuje publishedAt i ma withdrawnAt;
- zwykła operacja nie usuwa Publication powiązanej z Loan;
- publiczna projekcja zawiera wyłącznie PUBLISHED.

## 9. PublicationAuthor i PublicationCategory

Tabele łączące:

- klucz złożony publicationId + authorId albo categoryId;
- pole position nieujemne dla stabilnej kolejności;
- usunięcie Publication usuwa wyłącznie relacje, ale jest ograniczone historią;
- usunięcie użytego Author lub Category jest blokowane.

## 10. PublicationPdf

Tabela publication_pdfs.

| Pole | Typ logiczny | Reguła |
|---|---|---|
| id | UUID | klucz główny |
| publicationId | UUID | FK, unikalne |
| storageKey | varchar(512) | unikalne, niepubliczne |
| originalFileName | varchar(255) | znormalizowane, nieużywane jako ścieżka |
| mediaType | varchar(80) | zawsze application/pdf |
| byteSize | bigint | 1..25 MiB |
| checksumSha256 | char(64) | wymagane |
| uploadedById | UUID | FK do LIBRARIAN |
| createdAt | timestamptz | wymagane |
| updatedAt | timestamptz | wymagane |

Jedna publikacja ma najwyżej jeden bieżący PDF. Upload lub zastąpienie PDF jest
dozwolone tylko dla DRAFT. Dzięki temu treść aktywnych wypożyczeń nie zmienia
się bez nowej publikacji. Fizyczny plik pozostaje prywatny.

## 11. Loan

Tabela loans.

| Pole | Typ logiczny | Reguła |
|---|---|---|
| id | UUID | klucz główny |
| readerId | UUID | FK users, użytkownik READER |
| publicationId | UUID | FK publications |
| startAt | timestamptz | nie późniejsze niż now przy tworzeniu |
| dueAt | timestamptz | późniejsze niż startAt i now przy tworzeniu |
| storedStatus | LoanStoredStatus | początkowo ACTIVE |
| returnedAt | timestamptz | wymagane tylko dla RETURNED |
| createdById | UUID | FK users, użytkownik LIBRARIAN |
| createdAt | timestamptz | chwila utworzenia |
| updatedAt | timestamptz | chwila ostatniej mutacji |

### Ograniczenia bazodanowe

- dueAt > startAt;
- storedStatus = ACTIVE oznacza returnedAt IS NULL;
- storedStatus = RETURNED oznacza returnedAt IS NOT NULL;
- returnedAt, jeśli istnieje, nie może poprzedzać startAt;
- FK publikacji ma ON DELETE RESTRICT;
- FK readerId i createdById mają ON DELETE RESTRICT.

Porównania z bieżącym czasem i weryfikacja ról należą do warstwy aplikacyjnej,
ponieważ zwykły CHECK nie powinien zależeć od zmiennej chwili now.

### Status efektywny

~~~text
if storedStatus == RETURNED:
  RETURNED
else if dueAt <= now:
  EXPIRED
else:
  ACTIVE
~~~

Pole EXPIRED nie występuje w tabeli. Wszystkie projekcje API obliczają je tą
samą funkcją domenową.

### Brak aktywnego duplikatu

Aktywny duplikat istnieje, gdy dla tej samej pary readerId i publicationId jest
rekord:

- storedStatus = ACTIVE;
- dueAt > now.

Historia wygaśniętych rekordów nadal ma storedStatus ACTIVE, dlatego zwykły
unikalny indeks na statusie byłby błędny. Regułę egzekwuje transakcja
SERIALIZABLE z ponowieniem błędu serializacji i obowiązkowym testem
współbieżności.

Indeksy:

- readerId + createdAt desc + id;
- readerId + storedStatus + dueAt;
- publicationId + storedStatus + dueAt;
- createdById + createdAt;
- lista globalna: createdAt desc + id.

## 12. AuditEvent

Tabela audit_events.

| Pole | Typ logiczny | Reguła |
|---|---|---|
| id | UUID | klucz główny |
| occurredAt | timestamptz | wymagane |
| actorUserId | UUID | opcjonalne dla zdarzeń systemowych |
| action | varchar(120) | allowlista zdarzeń |
| resourceType | varchar(80) | wymagane |
| resourceId | UUID | opcjonalne |
| requestId | UUID | korelacja |
| metadata | jsonb | zminimalizowane i zredagowane |

AuditEvent jest append-oriented. Nie zawiera hasła, tokenu, cookie, storageKey,
pełnego body ani zawartości PDF.

Minimalne akcje MVP:

- READER_REGISTERED;
- SESSION_CREATED, SESSION_REVOKED, SESSION_REUSE_DETECTED;
- PUBLICATION_CREATED, PUBLICATION_UPDATED, PUBLICATION_PUBLISHED,
  PUBLICATION_WITHDRAWN, PDF_UPLOADED;
- LOAN_CREATED, LOAN_RETURNED;
- PDF_ACCESS_DENIED według zatwierdzonego limitu i polityki agregacji.

EXPIRED nie tworzy zdarzenia, ponieważ jest wynikiem funkcji czasu, a nie
mutacją.

## 13. SystemMetadata

Opcjonalna tabela system_metadata wspiera identyfikację wersji
deterministycznego seedu:

| Pole | Typ | Reguła |
|---|---|---|
| key | varchar(100) | klucz główny |
| value | text | wymagane |
| updatedAt | timestamptz | wymagane |

## 14. Seed demonstracyjny

Seed jest idempotentny i tworzy:

- około 20 fikcyjnych publikacji;
- fikcyjnych autorów i kategorie;
- bezpieczne przykładowe pliki PDF;
- pierwsze konto LIBRARIAN, jeśli dostarczono wymagane zmienne środowiskowe.

Seed:

- haszuje hasło;
- nie zapisuje jawnego hasła ani prawdziwych danych osobowych;
- nie tworzy publicznego konta LIBRARIAN przez API;
- nie nadpisuje istniejącego hasła przy zwykłym ponowieniu;
- ma osobny, jawny tryb resetu wyłącznie dla danych demonstracyjnych.

## 15. Kolejność migracji

1. User, Session i SystemMetadata;
2. Author, Category, Publication oraz relacje;
3. PublicationPdf i ograniczenia storage metadata;
4. Loan wraz z constraints i indeksami;
5. AuditEvent;
6. deterministyczny seed i fixtures.

Każda migracja ma plan rollbacku. Rollback nie może usuwać historii w środowisku
z danymi bez jawnego potwierdzenia skutku.

## 16. Retencja

MVP nie ma automatycznego usuwania kont, wypożyczeń ani audytu. Jest przeznaczone
do fikcyjnych danych demonstracyjnych. Retencja, anonimizacja, eksport danych,
backup i prawo do usunięcia wymagają osobnej decyzji przed użyciem realnych
danych.
