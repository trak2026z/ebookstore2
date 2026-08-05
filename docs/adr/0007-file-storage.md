# ADR-0007: Prywatny storage PDF

## Status

Accepted

## Kontekst

PDF może zostać pobrany tylko przez właściciela efektywnie aktywnego
wypożyczenia. Publiczny katalog statyczny omijałby tę regułę. MVP ma być prosty
i nie wymaga zewnętrznego object storage.

## Decyzja

- MVP obsługuje tylko application/pdf;
- Publication ma najwyżej jeden PublicationPdf;
- maksymalny rozmiar wynosi 25 MiB;
- rozszerzenie, zadeklarowany MIME i sygnatura pliku są weryfikowane;
- storageKey jest generowany przez backend i nigdy nie jest publiczny;
- nazwa klienta nie jest używana jako ścieżka;
- storage jest prywatnym wolumenem dostępnym tylko dla API;
- traversal i unsafe symlink są blokowane;
- upload lub zastąpienie jest dozwolone tylko dla DRAFT;
- backend wydaje kontrolowaną odpowiedź plikową po sprawdzeniu własności i
  statusu;
- odpowiedź ma application/pdf, attachment, no-store i nosniff;
- podpisane publiczne URL nie są używane w MVP;
- zwykłe WITHDRAWN nie blokuje PDF istniejącego ACTIVE;
- RETURNED i EXPIRED blokują kolejne pobrania.

## Świadome ograniczenie

System nie może usunąć PDF zapisanego wcześniej na urządzeniu czytelnika.
Czytnik online, streaming multimedialny, EPUB i DRM są poza MVP. Interfejs i
dokumentacja muszą komunikować to ograniczenie bez sugerowania pełnej kontroli
po pobraniu.

## Konsekwencje

Pozytywne:

- mała liczba komponentów;
- jedno miejsce kontroli dostępu;
- łatwe testy własności, czasu i nagłówków;
- brak publicznej ścieżki do pełnej treści.

Negatywne:

- API przenosi cały ruch PDF;
- skalowanie wielu instancji wymaga później współdzielonego storage;
- brak range requests i dużych plików w pierwszym MVP;
- skan antywirusowy jest osobnym etapem przed realnym wdrożeniem.

Okładki są odrębnym, kontrolowanym zasobem katalogowym i nie nadają prawa do
pełnego PDF.
