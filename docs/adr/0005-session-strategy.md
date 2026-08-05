# ADR-0005: Rotowana i unieważnialna sesja

## Status

Accepted

## Kontekst

Czytelnik i bibliotekarz powinni pozostać zalogowani po odświeżeniu strony, a
logout ma rzeczywiście odebrać możliwość użycia sesji. Access token w trwałym
storage przeglądarki zwiększa skutki XSS.

## Decyzja

- login i rejestracja tworzą rekord Session;
- access JWT żyje planowo 15 minut i pozostaje wyłącznie w pamięci frontendu;
- refresh token oraz sesja żyją planowo 7 dni bezczynności, z bezwzględnym
  limitem ustalonym w konfiguracji;
- refresh token jest rotowany i przesyłany w cookie HttpOnly;
- cookie ma Secure poza lokalnym HTTP, SameSite odpowiednie dla same-origin i
  ścieżkę ograniczoną do endpointów auth;
- operacje refresh i logout mają jawną ochronę CSRF;
- baza przechowuje wyłącznie currentTokenHash, currentGeneration i dane sesji;
- poprawnie podpisany token starszej generacji oznacza podejrzane ponowne użycie
  i unieważnia rodzinę;
- logout unieważnia bieżącą sesję;
- guard sprawdza rekord Session, User i rolę z bazy;
- publiczna rejestracja zawsze nadaje READER;
- LIBRARIAN nie jest tworzony przez publiczny endpoint.

## Konsekwencje pozytywne

- brak access tokenu w localStorage i sessionStorage;
- sesja przeżywa odświeżenie;
- logout ma skutek serwerowy;
- role nie zależą od stanu frontendu;
- wykrycie reuse ogranicza skutki kradzieży refresh tokenu.

## Konsekwencje negatywne

- każdy chroniony request wymaga dodatkowej weryfikacji sesji zgodnie z modelem
  zagrożeń;
- rotacja kilku równoległych kart wymaga testów wyścigu;
- cookie wymaga osobnej konfiguracji development i produkcji;
- wygasłe rekordy sesji wymagają polityki retencji przed realnym wdrożeniem,
  choć po expiresAt są zawsze odrzucane.

## Parametry wykonawcze

Dokładny limit bezwzględny i liczba równoległych sesji muszą zostać przypięte
przed implementacją. Fizyczna retencja wygasłych sesji wymaga osobnej decyzji
operacyjnej przed realnym wdrożeniem; MVP nie dodaje dla niej zadania
harmonogramowanego. Nie zmienia to modelu tokenów ani roli.

Access token nie może trafić do trwałego storage bez nowego threat modelu i ADR.
