<div align="center">

<img src="../../assets/icon/hop-icon-app.svg" width="96" alt="Ikona Hop – czteroramienna gwiazdka">

# Hop

**2.6.3**

- Schowek: rozwiniętą listę zawsze można z powrotem zwinąć.
- Monitor: na Apple Silicon temperatura procesora pochodzi z czujników rdzeni, tak jak w oknie chłodzenia, a grafika ma własny odczyt.
- Monitor: wiersz dysku może pokazywać wolne miejsce zamiast zajętego.

**2.6.2**

- Kreator pierwszego uruchomienia: „Pomiń” prowadzi do jednego ekranu podsumowania ze wszystkim, co jest włączone, a nowy krok skrótów ma ogólny przełącznik, więc klawisz panelu można wyłączyć.
- Ustawienia → Automatyzacja łączą agenta AI (Claude Code, Codex, Cursor, VS Code i inne programy): Hop pokazuje gotowe polecenie lub blok konfiguracji, a agent może potem ustawiać minutniki, dodawać zadania i włączać tracker. Działa przez hopctl mcp, serwer MCP.
- Tracker: historię można wyeksportować do CSV lub JSON.
- Ustawienia i podręcznik mają wyszukiwanie, jest też paleta poleceń.
- Drobiazgi: podpisy na półce mieszczą się pod ikonami, a most agentów mniej obciąża procesor.

**2.6.1**

- Tryb klapy nie pozwala Macowi zasnąć, nawet gdy inna aplikacja znów zezwoli na uśpienie.
- Monitor pokazuje, ile rdzeni procesora jest zajętych, na przykład 8/10.
- Minutnik: po zakończeniu dodaj 5 minut z powiadomienia. Tracker pokazuje twoją serię aktywnych dni.
- Shift-klik otwiera wpis ze schowka, półka przyjmuje pliki i foldery, a ukryty moduł wraca na swoje miejsce. Na zrzutach ekranu pasek ustawień rozmycia zawsze pozostaje na ekranie.

**2.6.0**

- Nowy moduł prompter: pokazuje tekst do czytania nad ekranem podczas transmisji lub prezentacji.
- Poprawiono błędy zamkniętej pokrywy i chłodzenia.
- Deinstalator usuwa aplikacje z App Store: prosi o hasło administratora zamiast pełnego dostępu do dysku.
- Poprawiono inne drobne błędy.

**2.5.10**

- Tryb klapy pozostaje włączony po ponownym otwarciu klapy, niezależnie od tego, jak długo była zamknięta.

**2.5.9**

- Tryb klapy działa, dopóki go nie wyłączysz, nie minie jego czas albo Mac nie uśpi się lub nie wyłączy.
- Menu usuwania torrenta mieści się w jednym wierszu. Powiadomienie o chłodzeniu pojawia się tylko po ręcznym trybie wentylatorów.

**2.5.8**

- Polecenia od agentów AI zawsze trafiają do Hop, nawet gdy obok jest zainstalowana testowa wersja Hop.

**2.5.7**

- Przy zamkniętej pokrywie i wygaszonym ekranie Awake i przełącznik pokrywy nie wyłączają się już po około półtorej minuty. Gdy zabezpieczenie wyłączy przełącznik pokrywy, Awake działa dalej.

**2.5.6**

- Uruchamianie miksera dźwięku i zatrzymywanie Hop Mix nie wstrzymują już Hop. Mikser pokazuje start od razu po kliknięciu.

**2.5.5**

- Przyciski reagują od razu po kliknięciu: tryb zamkniętej pokrywy, tryby chłodzenia, VPN, filtr sieci, blokada klawiatury, uruchamianie przy logowaniu i zatrzymanie testu prędkości. Odrzucona zmiana wraca z podaniem przyczyny.
- Usuwanie aplikacji, opróżnianie kosza, instalowanie aktualizacji i układanie okien nie wstrzymują już Hop.

**2.5.3**

- Własne wtyczki: importuj pliki w ustawieniach. Każda wtyczka jest początkowo wyłączona i przed uruchomieniem prosi o dostęp.
- Tryb chłodzenia działa po wybraniu, a monitor pokazuje potwierdzony tryb. Mac bez wentylatorów wyraźnie o tym informuje.
- Przełącznik pokrywy i minutnik Awake działają niezależnie.
- Najedź na wpis schowka, aby zobaczyć tekst lub obraz. Skrót schowka jest domyślnie wyłączony.

[SDK](../plugins/sdk-v1.md) · [utwórz własną wtyczkę](../plugins/authoring.md)

**Malutki towarzysz na pasku menu macOS: timer, śledzenie czasu, lista
zadań, blokada uśpienia, monitor systemu, historia schowka, konwerter
plików, menedżer okien, lekki klient torrentów, zrzuty ekranu, rysowanie
na ekranie, rozpoznawanie tekstu i nie tylko. Włączasz te, których
potrzebujesz, i rozkładasz je na maksymalnie czterech kartach na ikonie.
Jedno kliknięcie – i wszystko, czego potrzebujesz, jest pod ręką.**

[![Latest release](https://img.shields.io/github/v/release/antonyshakirov/hop)](https://github.com/antonyshakirov/hop/releases/latest)
[![Downloads](https://img.shields.io/endpoint?url=https%3A%2F%2Fhop.tools%2Fapi%2Fhop%2Fdownloads&color=ffd60a)](https://hop.tools/api/hop/downloads)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../../LICENSE)
![Platform](https://img.shields.io/badge/macOS-14%2B-black)
[![Stars](https://img.shields.io/github/stars/antonyshakirov/hop?style=social)](https://github.com/antonyshakirov/hop/stargazers)

[Local verification](../local-verification/README.md)

<a href="https://trendshift.io/repositories/213776"><img src="https://trendshift.io/api/badge/trendshift/repositories/213776/daily?language=Swift" alt="Trendshift: Swift repository of the day" width="250" height="55"></a>

⭐ Hop potrzebuje 225 gwiazdek, żeby trafić do oficjalnego katalogu Homebrew, a każda gwiazdka go do tego przybliża.

📣 Obserwuj Hop na [Instagramie](https://www.instagram.com/hop.tools/) i [X](https://x.com/hoptools).

[![Support the project](https://img.shields.io/badge/support%20the%20project-555?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0iI0ZGNDUzQSI%2BPHBhdGggZD0iTTEyIDIxLjM1bC0xLjQ1LTEuMzJDNS40IDE1LjM2IDIgMTIuMjggMiA4LjUgMiA1LjQyIDQuNDIgMyA3LjUgM2MxLjc0IDAgMy40MS44MSA0LjUgMi4wOUMxMy4wOSAzLjgxIDE0Ljc2IDMgMTYuNSAzIDE5LjU4IDMgMjIgNS40MiAyMiA4LjVjMCAzLjc4LTMuNCA2Ljg2LTguNTUgMTEuNTRMMTIgMjEuMzV6Ii8%2BPC9zdmc%2B)](https://web.tribute.tg/d/Nvk)

[Bahasa Indonesia](README.id.md) · [Deutsch](README.de.md) · [English](../../README.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md) · **Polski** · [Português](README.pt.md) · [Türkçe](README.tr.md) · [Tiếng Việt](README.vi.md) · [Русский](README.ru.md) · [Српски](README.sr.md) · [עברית](README.he.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [ไทย](README.th.md) · [한국어](README.ko.md) · [中文](README.zh.md) · [日本語](README.ja.md)

<img src="https://hop.tools/screens/pl/overview.webp" width="360" alt="Panel Hop – timer na pasku menu z wyświetlaczem matrycowym, presetami i cyklami pracy i odpoczynku">

</div>

Hop mieszka na pasku menu Twojego Maca i zastępuje garść drobnych
narzędzi: timer w stylu Pomodoro, śledzenie czasu z listą zadań, blokadę
uśpienia w duchu caffeinate, monitor systemu, menedżer schowka, konwerter
plików „przeciągnij i upuść", przyciąganie okien, zaporę aplikacji oraz lekki klient torrentów – jedna lekka, natywna aplikacja, w której używane moduły
rozkładasz na maksymalnie czterech kartach na ikonie.


## Pobierz

- **[Hop.dmg](https://github.com/antonyshakirov/hop/releases/latest/download/Hop.dmg)** – otwórz i przeciągnij `Hop.app` do katalogu Aplikacje (zalecane)
- Homebrew: `brew install --cask antonyshakirov/tap/hop`
- `Hop-x.y.z.zip` – ta sama aplikacja jako zwykłe archiwum (używa go wbudowany aktualizator); zobacz [najnowsze wydanie](https://github.com/antonyshakirov/hop/releases/latest)
- Szybki mirror: [hop-dl.b-cdn.net/products/hop/Hop.dmg](https://hop-dl.b-cdn.net/products/hop/Hop.dmg)

Hop jest podpisany Apple Developer ID i notaryzowany przez Apple, więc macOS
otwiera go jak każdą inną aplikację. Kod źródłowy jest publiczny, a
wbudowane aktualizacje są weryfikowane podpisem Ed25519. Wymaga macOS 14 lub
nowszego.

### 2.4.6

### 2.4.5

- pasek menu: wybierz miejsce na dysku, pamięć, baterię i inne dane
- ustawienia: moduły pogrupowane według funkcji
- panel: wysokość dopasowana do każdej karty

### 2.4.4

- Śledzenie czasu: poprawiono edycję zapisanych czasów trwania za pomocą klawiatury.
- Pola czasu przyjmują tylko cyfry i dwukropki. Wskazówka i wpisana wartość mają takie samo wyrównanie.

### 2.4.3

- Torrenty: niewybrane pliki nie są już tworzone ani zmieniane.
- Śledzenie czasu: zmiana długości sesji zachowuje dokładny czas rozpoczęcia.

### 2.4.1

- Ponowne kliknięcie ikony na pasku menu ukrywa panel.
- Pola liczbowe zachowują wpisane wartości przy przechodzeniu między ustawieniami.
- Przy jednej karcie wiersz ustawień i zamykania jest ukryty. Obie opcje pozostają w menu prawego przycisku myszy na ikonie.

### 2.3.2

- Monitor systemu: pamięć i obciążenie grafiki zapalają wskaźnik problemów na pasku menu, a obciążenie grafiki ma własne progi.
- Nie usypiaj: sesja i praca z zamkniętą pokrywą wracają po aktualizacji.

### 2.3.1

- Przy dwóch ekranach panel zostaje przy pasku menu, gdy jego zawartość jest wyższa niż ekran.

### 2.3.0

- Hop znajduje i usuwa pozostałości aplikacji, które nie zostały usunięte do końca.
- macOS 27: lepsza zgodność.
- Schowek: prawym przyciskiem można zapisać wpis do pliku.
- Torrenty: można usunąć pojedynczy plik torrenta, a prawy przycisk na wierszu otwiera menu.
- Blokowanie ruchu: przełącznik filtra w oknie.
- Inne poprawki błędów i ulepszenia.

### 2.2.1

- Moduł „blokowanie ruchu” nie pokazuje już komunikatu przy ponownym uruchomieniu filtra.

### 2.2.0

- Nowy moduł „blokowanie ruchu”: zobacz, które programy wychodzą do sieci i dokąd, i jednym kliknięciem zablokuj cały program albo tylko jeden jego adres.
- Hop jest dostosowany do macOS 27.
- Rozpoznawanie tekstu: pierwsze odczytanie po aktualizacji działa od razu, a ustawienie decyduje, czy otwiera się okno.
- Test prędkości można przerwać wcześniej.

### 2.1.8

- poprawki błędów

## Funkcje

### Przestrzenie

Ikona mieści do czterech kart, a każdy moduł przeciągasz na wybraną kartę:
timer na jedną, monitor na drugą, rzadko używane na bok. Przycisk zasilania obok modułu
wyłącza go: zostaje na swoim miejscu, ale przestaje działać – bez skrótu, bez
znaku, bez zbierania czegokolwiek w tle.

### Timer i cykle

Odliczanie na matrycy punktowej, które ustawiasz jednym gestem:
przeciągnij cyfry, wpisz czas jak na mikrofalówce albo wybierz preset.
Cykle pracy i odpoczynku (25/5 Pomodoro, 52/17, 90/15 – albo własne),
stoper, kieszeń, która przechowuje działający timer, gdy próbujesz
innego, oraz alert końcowy, który może przy okazji wstrzymać odtwarzane
media. Gdy odliczanie się kończy, rozlega się jeden dźwięk, a cyfry migają,
aż je wyzerujesz.

<div align="center">
<img src="https://hop.tools/screens/pl/timer.webp" width="420" alt="Hop – Timer i cykle">
</div>

→ [Pomodoro timer for Mac](https://hop.tools/features/pomodoro-timer/)

### Śledzenie czasu i zadania

Zadania można zebrać w projekty, każdy z własną sumą, a przełącznik nad listą
pokazuje dziś, tydzień albo całość. Trwające zadanie liczy bieżący odcinek, od
zera; ✓ obok zamyka odcinek, a w wierszu wraca suma za okres. Otwórz zadanie,
a zobaczysz wszystkie jego odcinki: zmienić długość albo moment, dopisać
sesję, której nikt nie mierzył, albo skasować wpis; poprawki ręczne są na tej
samej liście, więc wiersze sumują się do liczby nad nimi. Jeśli któreś działa
za długo, po ośmiu godzinach przypomni o tym baner. Obok jest osobna lista
rzeczy do zrobienia, w której ukończone spada na dół.

Kilka zadań może iść równocześnie, a na pasku menu widać zegar uruchomiony
jako ostatni.

Kliknij zadanie, a wiersz się rozwinie: pełny tekst w pierwszej linii, opis
poniżej, gwiazdka dla ulubionych. Zadanie może mieć przypomnienie – dzień,
godzinę i dowolne dni tygodnia do powtarzania – a Hop da znać, gdy przyjdzie
pora: baner z «odłóż» i «gotowe», dźwięk, znak na pasku menu; każde włącza się
osobno.

**Zadania może dodawać także twój agent AI.** Lista to zwykły plik JSON, a Hop
odczytuje zmiany na bieżąco, więc agent – albo skrypt, albo ty w edytorze
tekstu – może dopisać zadanie i zobaczyć, jak się pojawia. Hop wykonuje też
polecenia z pliku i rozumie linki `hop://`: ten sam agent albo skrót zbudowany
wokół takiego odnośnika może uruchomić minutnik, dodać zadanie z przypomnieniem
lub sprawdzić, co jest uruchomione. Zobacz [docs/automation.md](../automation.md).

<div align="center">
<img src="https://hop.tools/screens/pl/tracker.webp" width="420" alt="Hop – Śledzenie czasu i zadania">
</div>

→ [Time tracker for Mac](https://hop.tools/features/time-tracker/)

### Blokada uśpienia

Utrzymuje Maca w stanie czuwania od 15 minut do ∞. „ekran pozostaje włączony” utrzymuje też podświetlenie.

Przycisk pokrywy przełącza tryb zamkniętej pokrywy niezależnie od Awake. nie wybiera ∞ ani nie zmienia minutnika. bursztyn oznacza aktywność.

Przy zamkniętej pokrywie tryb kończy się po systemowym czasie bezczynności, jeśli żadna aplikacja nie utrzymuje Maca w czuwaniu. macOS decyduje o uśpieniu; tryb wentylatorów pozostaje.

Tryb działa przez usługę w tle, zatwierdzaną raz w Ustawieniach systemowych. usługa sama przywraca sen i sterowanie wentylatorami: przy 10% baterii bez zasilania, przy ostrzeżeniu macOS o przegrzaniu, zaraz po zamknięciu lub awarii Hop oraz po 90 sekundach, gdy Hop przestanie odpowiadać.

Aktualizacje czekają na wyłączenie obu funkcji. ustaw Maca na twardej, wentylowanej powierzchni.

<div align="center">
<img src="https://hop.tools/screens/pl/awake.webp" width="420" alt="Hop – Blokada uśpienia">
</div>

→ [Keep your Mac awake](https://hop.tools/features/keep-mac-awake/)

### Monitor systemu

Obciążenie i temperatura CPU i GPU, pamięć i swap, sieć, dysk, kondycja
baterii i pobór mocy – wartości na żywo z wykresami sparkline, progi kolorów,
które ustawiasz samodzielnie, °C/°F i linia czasu działania. Odczyty pochodzą
prosto z macOS i odświeżają się tylko wtedy, gdy karta jest otwarta. Wiersz
pamięci ostrzega także wtedy, gdy dużo pamięci trafiło na dysk, a nie tylko
gdy sam macOS zgłasza ciasnotę.

<div align="center">
<img src="https://hop.tools/screens/pl/system.webp" width="420" alt="Hop – Monitor systemu">
</div>

→ [System monitor for Mac](https://hop.tools/features/system-monitor/)

chłodzenie: automatycznie / maksimum / stałe obroty / według temperatury. Sterowanie ręczne jest dostępne na zgodnych Macach z wentylatorami.

Usługa zatwierdzona przez administratora steruje wentylatorami i chroni sesje przy zamkniętej pokrywie.

aktualizacje czekają na wyłączenie obu funkcji. ustaw Maca na twardej, wentylowanej powierzchni.

### Historia schowka

Ostatnie 100 (do 300) skopiowanych rzeczy – tekst, obrazy i pliki – jedno
kliknięcie, by skopiować ponownie albo wkleić prosto do poprzedniej
aplikacji. Skopiowane pliki są pamiętane po nazwie (kilka naraz pokazuje
się jako „nazwa +N"), a wklejenie przywraca sam plik. Hasła i inne ukryte
dane wejściowe nigdy nie są zapisywane.

Skrót otwierający historię jest domyślnie wyłączony. Ustaw go w ustawieniach → skróty. ⌘1–⌘9 kopiuje wynik; strzałki i enter wybierają i kopiują. Escape zamyka okno.

<div align="center">
<img src="https://hop.tools/screens/pl/clipboard.webp" width="420" alt="Hop – Historia schowka">
</div>

→ [Clipboard history for Mac](https://hop.tools/features/clipboard-history/)

### Konwerter plików

Upuść na panel paczkę obrazów, PDF-ów, wideo lub audio: na wyjściu JPEG, PNG,
HEIC, AVIF i WebP; kompresja PDF; zmniejszanie wideo w HEVC z uczciwym,
aktualizowanym na żywo szacunkiem rozmiaru jeszcze przed konwersją. Wszystko
jest przetwarzane lokalnie. Wideo można też przekadrować przy konwersji –
9:16, 4:5, kwadrat albo 16:9, z przycięciem, pasami lub na rozmytej kopii – a
kompresja ma własny poziom, więc obiecany rozmiar jest tym, który wychodzi.

Jeden przycisk ustawia klip pod to, dokąd trafi – reels, feed, tiktok, shorts
albo youtube – zapisując kadr, rozdzielczość i kompresję według zaleceń samej
platformy, a obok suwaka pokazuje wynikowy bitrate. MKV i WebM są najpierw
przepakowywane do MP4 (macOS nie otwiera żadnego) przez małego pomocnika,
który pobiera się raz. Dokumenty Pages, Numbers i Keynote eksportują partiami
same aplikacje: do PDF albo do docx, xlsx i pptx.

Strony internetowe też się konwertują: wklej adres albo upuść zapisaną stronę,
a wyjdzie PDF, docx, Markdown, RTF lub czysty tekst.

<div align="center">
<img src="https://hop.tools/screens/pl/converter.webp" width="480" alt="Hop – Konwerter plików">
</div>

→ [File converter for Mac](https://hop.tools/features/file-converter/)

### Menedżer okien

Przyciągaj okna do połówek, ćwiartek, jednej trzeciej ekranu i na środek
kliknięciem w glif strefy albo skrótem ⌃⌥ – bez dodatkowej aplikacji.

<div align="center">
<img src="https://hop.tools/screens/pl/windows.webp" width="420" alt="Hop – Menedżer okien">
</div>

→ [Window manager for Mac](https://hop.tools/features/window-manager/)

### Torrenty

Lekki klient BitTorrent w tym samym panelu: upuść plik .torrent albo
wklej link magnet, wybierz dokładnie, które pliki pobrać – przed
pobieraniem albo nawet w jego trakcie – wstrzymuj, wznawiaj i seeduj,
z opcjonalnym zatrzymaniem przy ratio 1.0. Moduł jest domyślnie
wyłączony; po włączeniu silnik open source jest pobierany osobno jako
niewielki pakiet (~26 MB, z weryfikacją podpisu) i komunikuje się z
Hopem wyłącznie przez lokalny port. Hop może też zostać domyślną
aplikacją dla plików .torrent i linków magnet.

<div align="center">
<img src="https://hop.tools/screens/pl/torrents.webp" width="420" alt="Torrenty Hop – lekki klient BitTorrent w panelu na pasku menu">
</div>

→ [Lightweight torrent client for Mac](https://hop.tools/features/torrent-client/)

### Archiwa plików

Wiersz modułu otwiera okno i to w nim się upuszcza – ⌘V też działa, od razu z
kilkoma plikami. To, co dodasz, czeka na liście, dopóki nie naciśniesz
przycisku: archiwa są rozpakowywane, cała reszta trafia do jednego archiwum.
Wynik ląduje domyślnie na biurku, a można też obok oryginału albo w dowolnym
wybranym folderze. Obsługiwane są zip, rar, 7z, tar, tar.gz, tar.bz2, tar.xz i
gz; dla rar i 7z przy pierwszym spotkaniu pobiera się mały pomocnik (~6 MB) ze
sprawdzonym podpisem. Hop rozpakowuje rar, ale nigdy go nie tworzy – format jest
zastrzeżony. «Hop domyślnie dla archiwów» w ustawieniach oferuje tylko rar, gdy
nie obsługuje go aplikacja Apple, i może odebrać rar aplikacjom innych firm;
zip, 7z i formaty natywne zostają przy Narzędziu archiwizacji. Działa też przy
ukrytym module, a karta pokazuje prawdziwy stan, więc nigdy nie ogłosi się domyślną, gdy Finder oddał już tę rolę innej aplikacji. Podwójne kliknięcie archiwum w Finderze rozpakowuje je tuż obok pliku, we własnym niewielkim oknie postępu, a nieudana próba nie zostawia niczego ukrytego. Pliki, które otwiera Hop, mają własną ikonę z nazwą formatu, więc folder czyta się jednym spojrzeniem.

<div align="center">
<img src="https://hop.tools/screens/pl/archives.webp" width="480" alt="Hop – Archiwa plików">
</div>

→ [Unzip rar, 7z and zip on your Mac](https://hop.tools/features/archive-manager/)

### Dokumenty

Konwerter nauczył się dokumentów: markdown → PDF składany przez sam Hop, pliki
Word (.docx, .doc, .rtf) → PDF albo markdown, a także tekst z PDF-a jako
markdown – zeskanowaną stronę czyta Vision od Apple. Natywnie i offline, bez
dołączonego pakietu biurowego i bez pobierania.

→ [Document conversion on Mac](https://hop.tools/features/file-converter/)

### Próbnik koloru

Pobierz lupą systemową dowolny kolor z ekranu – zostaje na liście, a w każdym
wierszu hex, rgb i hsl stoją we własnych kolumnach: klikasz jeden i ten zapis
się kopiuje. Kolejność nie zmienia się pod kursorem, ile kolorów przechowywać i
ile wierszy pokazywać ustawisz w ustawieniach, a uprawnienie do nagrywania
ekranu nie jest potrzebne: lupa zwraca jeden kolor i nic więcej.

<div align="center">
<img src="https://hop.tools/screens/pl/colors.webp" width="420" alt="Hop – Próbnik koloru">
</div>

→ [Color picker for Mac](https://hop.tools/features/color-picker/)

### Rozpoznawanie tekstu

Zaznacz obszar ekranu albo upuść obraz w oknie i wklej go przez ⌘V: tekst i
kody QR z niego pojawią się w oknie, w którym można je przeczytać, poprawić i
skopiować, a jednocześnie trafią do historii schowka. Podziały wierszy zostają,
więc tabela czy fragment kodu pozostają czytelne. Rozpoznaje Vision od Apple,
w całości na tym Macu.

Jeśli w odczycie jest adres internetowy, pojawia się przycisk «otwórz link»:
link z kodu QR na rachunku otwiera się wprost w przeglądarce, bez sięgania po
telefon. Tylko adresy internetowe: zeskanowany kod to obce wejście, więc numer
telefonu, hasło Wi-Fi albo wizytówka zostają zwykłym tekstem.

<div align="center">
<img src="https://hop.tools/screens/pl/recognition.webp" width="480" alt="Hop – Rozpoznawanie tekstu">
</div>

→ [Text recognition for Mac](https://hop.tools/features/text-recognition/)

→ [Scan a QR code on your Mac](https://hop.tools/features/scan-qr-code-on-mac/)

### Zrzuty ekranu

Zaznacz obszar, zrób zdjęcie okna pod wskaźnikiem albo całego ekranu — edytor otworzy się z gotowym obrazem. Opisz go ołówkiem, zakreślaczem, strzałkami, figurami, numerowanymi krokami i tekstem, ukryj poufne za rozmyciem lub mozaiką — albo rozmyj wszystko OPRÓCZ tego, co pokazujesz. Potem zapisz plik lub skopiuj do schowka.

Ten sam obszar powtórzysz jednym klawiszem, a właśnie tego wymaga seria zrzutów z jednego ekranu. Obraz można ubrać na stronę: tło, powietrze dookoła, zaokrąglone rogi, cień, ramka przeglądarki i własny znak wodny, tekstem lub obrazkiem.

<div align="center">
<img src="https://hop.tools/screens/pl/shot.webp" width="480" alt="Hop – Edytor zrzutów ekranu">
</div>

→ [Screenshots on Mac](https://hop.tools/features/screenshots/)

### Rysowanie na ekranie

Rysuj wprost na ekranie podczas rozmowy, nagrania albo przeglądu: ołówek, szeroki zakreślacz, pod którym tekst pozostaje czytelny, strzałki, figury i numerowane kroki. Znikający tusz gaśnie sam kilka sekund po uniesieniu wskaźnika, więc nie trzeba niczego sprzątać w pół zdania. Lupa i rozmycie działają także na żywym ekranie: powiększ szczegół, żeby zobaczyli go wszyscy w rozmowie, albo zasłoń nazwisko, którego tam być nie powinno.

Jeden przełącznik oddaje kliknięcia aplikacjom pod spodem, a znaki zostają na ekranie, więc możesz dalej pracować z notatkami przed oczami. «Zapisz» i «kopiuj» rejestrują ekran razem z rysunkiem. Inni widzą znaki, gdy udostępniasz cały ekran; pojedyncze udostępnione okno macOS składa samodzielnie i żadna warstwa nie może się do niego dołączyć.

<div align="center">
<img src="https://hop.tools/screens/pl/annotate.webp" width="480" alt="Hop – Rysowanie na ekranie">
</div>

→ [Draw on your screen](https://hop.tools/features/draw-on-screen/)

### Blokada klawiatury

Naciśnij 1, 5 albo 15 minut – lub ∞ – i cała klawiatura przestaje odpowiadać,
żeby dało się ją przetrzeć bez wyłączania Maca i zamykania pokrywy. Zasłona
tłumaczy, co się dzieje, a ikona na pasku menu zmienia się w klawiaturę. Wyjścia
są cztery: przycisk na zasłonie, przycisk w panelu, samo otwarcie panelu albo
przytrzymanie esc + shift przez pięć sekund. Krótkie naciśnięcie przycisku zasilania
też jest połykane; przytrzymanie nadal wyłącza Maca, bo robi to sprzęt.

<div align="center">
<img src="https://hop.tools/screens/pl/keyboard.webp" width="480" alt="Hop – Blokada klawiatury">
</div>

→ [Lock your Mac keyboard](https://hop.tools/features/keyboard-lock/)

### Test prędkości

Jedno dotknięcie mierzy łącze narzędziem samego macOS (networkQuality, serwery Apple) – pobieranie, wysyłanie i responsywność, a ostatni wynik zostaje w wierszu.

<div align="center">
<img src="https://hop.tools/screens/pl/speed.webp" width="420" alt="Hop – Test prędkości">
</div>

→ [Internet speed test for Mac](https://hop.tools/features/internet-speed-test/)

### Ikona na pasku menu

Na ikonie siedzą małe znaczniki: biegnący czas, blokada uśpienia, przypomnienie, które
zadzwoniło, kropka, gdy VPN jest podniesiony (pomarańczowa, gdy nic już nie
przechodzi), i strzałki, gdy idą torrenty – kolorowe albo monochromatyczne, każdy da
się wyłączyć. Własne okna Hopa pojawiają się w Docku, dopóki są otwarte, więc
kliknięcie przywraca okno zamiast otwierać panel, a z ostatnim oknem znika też ikona.

### Motywy, skróty i tryb awaryjny

Ciemny i jasny motyw z fakturą ziarna filmowego, skróty globalne, uruchamianie przy logowaniu i tryb awaryjny, który wyciąga aplikację z pętli awarii – wszystko w jednym oknie ustawień.

<div align="center">
<img src="https://hop.tools/screens/pl/settings.webp" width="480" alt="Hop – Ustawienia">
</div>

### VPN

Wszystkie VPN, które zna twój Mac, każdy z własnym przełącznikiem, czyjkolwiek by
był. Hop czyta listę prosto z ustawień systemowych: klient zainstalowany wczoraj
pojawia się sam, usunięty znika. Nie ma tu nic do dodawania ani konfigurowania
i nie trzeba czekać, aż ktoś doda obsługę konkretnego dostawcy.

Włączaj i wyłączaj tunel, nie otwierając niczego. Dopóki stoi, w rogu ikony na pasku
menu świeci mała kropka, obok pozostałych wskaźników, więc widać ją przy zamkniętym
panelu: zielona, dopóki coś przechodzi, pomarańczowa, gdy tunel jest włączony, ale nic
przez niego nie wraca. Cicho zmarłe połączenie przestaje wyglądać na sprawne, a panel
pokazuje, o który wiersz chodzi. Kliknij nazwę, a otworzy się okno samego VPN na te
chwile, kiedy jest potrzebne – żeby wybrać kraj albo zmienić ustawienie – a gdy je
zamkniesz, Hop znów zamknie aplikację. Nie wisi więc w Docku i na pasku menu dla
przełącznika, którego dotykasz dwa razy w tygodniu. Połączenie zostaje: tunel trzyma
system, nie aplikacja.

W wierszu widać to, co zgłasza sam klient: nazwę i w nawiasie to, co dodaje
konfiguracja, zwykle kraj. Hop nie zgaduje kraju z adresu serwera: rejestr mówi,
gdzie zakres jest zarejestrowany, a nie gdzie stoi maszyna. Błędny kraj podany
z pełnym przekonaniem jest gorszy niż żaden.

Kropkę można wyłączyć w ustawieniach – moduł i jego przełączniki działają i bez niej.

<div align="center">
<img src="https://hop.tools/screens/pl/vpn.webp" width="420" alt="Hop – Przełączniki VPN">
</div>

→ [VPN switcher for Mac](https://hop.tools/features/vpn-switcher/)

### Blokowanie ruchu

Zobacz, które programy na twoim Macu łączą się z siecią i dokąd – i zablokuj którykolwiek z nich. Każdy program, który się połączy, pojawia się razem z adresami, do których dotarł. Jedno kliknięcie w jego etykietę odcina cały program od sieci; otwórz go, a jeden adres można zablokować osobno – na przykład sprawdzanie licencji, podczas gdy reszta ruchu idzie dalej. Regułę można ustawić, zanim program w ogóle się połączy: każda zainstalowana aplikacja jest na liście, a lista adresów wczytana z pliku (jeden w wierszu albo plik hosts) jest blokowana dla wszystkich programów naraz. Wiersz w panelu liczy blokady; okno za nim przechowuje resztę, a wiersz zostaje na swoim miejscu, gdy go zmieniasz.

Hop robi to za pomocą filtra sieciowego, który macOS udostępnia właśnie do tego zadania – tego samego rodzaju, którego używają LuLu i Little Snitch. Za pierwszym razem macOS prosi o zgodę na niego w ustawieniach systemowych. Filtr decyduje przy pierwszym pakiecie połączenia i nigdy nie zagląda do środka: blokuje cały serwer, nigdy jedną stronę na nim, a Hop niczego nie odszyfrowuje. Jeśli filtr kiedyś się zatrzyma, internet nadal działa – nic nie jest blokowane, dopóki nie wróci – a wyłączenie modułu zatrzymuje twoje blokady, nie internet.

Moduł jest domyślnie włączony i zachowuje się cicho: bez reguł wszystko przechodzi. Pytanie o nowe połączenia to ustawienie – włączone, karta w prawym górnym rogu pyta o połączenie, którego nie obejmuje żadna reguła, dla tego adresu albo całego programu.

<div align="center">
<img src="https://hop.tools/screens/pl/network.webp" width="560" alt="Hop – blokowanie ruchu: programy, ich adresy, dozwolone i zablokowane">
</div>

→ [App firewall for Mac](https://hop.tools/features/app-firewall/)

### Aplikacje

Siatka programów, które otwierasz przez cały dzień – jednym kliknięciem, bez
wyprawy do folderu z aplikacjami. Naciśnij + i wybierz je albo przeciągnij z
Findera; w rzędzie mieści się dziewięć, rzędów może być do ośmiu.

Przeciągnij ikonę, żeby ją przestawić: żółta linia pokazuje, między którymi
ikonami wyląduje, a reszta rozsuwa się jak na ekranie głównym. Przycisk edycji
włącza kołysanie, każda ikona dostaje ✕, a siatce można nadać własną nazwę; tam
też wyłącza się podpisy pod ikonami, jeśli rozpoznajesz aplikacje z wyglądu.
Siatek możesz mieć dowolnie wiele – praca na jednej przestrzeni, reszta na
drugiej – każda ma swoje aplikacje.

Siatki powstają i znikają tam, gdzie układasz moduły: w ustawieniach albo w
samej tabeli modułów, gdzie ✕ na chipie siatki usuwa ją na dobre. Nowa siatka
zaczyna pusta i tak o sobie pisze, dopóki jej nie wypełnisz.

<div align="center">
<img src="https://hop.tools/screens/pl/apps.webp" width="420" alt="Hop – Siatka aplikacji">
</div>

→ [App launcher for Mac](https://hop.tools/features/app-launcher/)

### Usuwanie aplikacji

Upuść aplikację na wiersz albo wybierz ją z listy wszystkiego, co zainstalowane – zniknie razem z tym, co zostawiła w jakichś trzydziestu miejscach: application support, pamięci podręczne, preferencje, kontenery, launch agents, wtyczki, kwity instalacji i reszta. Każda aplikacja na liście pokazuje, ile waży: pakiet i dane osobno. Aplikacja leżąca już w koszu też zostanie rozpoznana: identyfikator pochodzi z pakietu w koszu albo wynika z pozostałości, które go nazywają.

Nic nie jest kasowane. Wszystko trafia do kosza, więc pomyłka kosztuje przywrócenie, a nie plik, a czego macOS nie oddaje, jest nazwane z powodem, a nie po cichu pominięte.

<div align="center">
<img src="https://hop.tools/screens/pl/uninstall.webp" width="480" alt="Hop – Usunięcie aplikacji ze wszystkim, co zostawiła">
</div>

Ten sam moduł sprząta, nic nie usuwając: każda aplikacja z pamięcią podręczną, największe na górze; instalatory w Pobranych, na Biurku i w Dokumentach; dane aplikacji usuniętych lata temu; i kosz wraz z rozmiarem. Jeden ptaszek bierze całą sekcję. Czego celowo nie rusza, też jest wypisane – kontener, w którym cache leży razem z danymi, choćby dwadzieścia gigabajtów komunikatora: co z tego można wyrzucić, wie tylko sama aplikacja.

<div align="center">
<img src="https://hop.tools/screens/pl/clean.webp" width="480" alt="Hop – Czyszczenie cache, instalatorów, pozostałości i kosza">
</div>

→ [Uninstall apps on your Mac](https://hop.tools/features/app-uninstaller/)

### Dźwięk

Wybiera urządzenia audio i reguluje ich głośność. Wyciszany jest tylko ten mikrofon; aplikacje z innym mikrofonem działają bez zmian

Nagrywa do 10 sekund. Zatrzymaj i odsłuchaj. Próbka pozostaje w pamięci do zamknięcia tego okna. Domyślne używa urządzeń wybranych w macOS.

Włącz mikser, aby sterować każdą aplikacją osobno. każde wejście ma wzmocnienie do 200%, redukcję szumu i bas. wybierz Hop Input w aplikacji, aby użyć przetworzonego dźwięku. mikser działa po zamknięciu okna; wyłącz go, aby zwolnić wejścia.

## Języki

Bahasa Indonesia, Deutsch, English, Español, Français, Italiano, Nederlands, Polski, Português, Türkçe, Tiếng Việt, Русский, Српски, עברית, العربية, فارسی, اردو, हिन्दी, ไทย, 한국어, 中文, 日本語 – aplikacja od razu podąża za językiem
Twojego systemu.

## Wesprzyj projekt

Hop jest darmowy i taki zostanie. Jeśli zasłużył na miejsce na twoim pasku menu,
dobrowolne wsparcie pomaga wypuszczać nowe funkcje i dopracowywać te, które już
są – płaci za czas, i tylko za to.

**[→ Wesprzyj Hopa](https://web.tribute.tg/d/Nvk)**

## Prywatność – i dlaczego uprawnienia można spokojnie dać

**Hop nie zbiera niczego. Ani teraz, ani później.** Brak własnego serwera, brak
analityki, brak telemetrii, brak kont, brak raportów awarii. O każde uprawnienie
poniżej macOS pyta dopiero wtedy, gdy naprawdę używasz funkcji, która go
potrzebuje, i istnieje ono właśnie po to, żeby ta funkcja działała – przy okazji
nic nie jest zbierane. Nie musisz w to wierzyć: aplikacja jest open source, a
kodu, który miałby cokolwiek zbierać, po prostu nie ma. Poszukaj w tym
repozytorium SDK do śledzenia albo wywołania analityki – nie znajdziesz.

Wszystko działa lokalnie: bez serwera, bez analityki, bez kont.
Aplikacja łączy się z siecią tylko po to, by sprawdzić aktualizacje,
gdy uruchamiasz wbudowany test prędkości, oraz – jeśli włączysz moduł
torrentów – by raz pobrać silnik i przesyłać sam ruch torrentowy.
Sprawdzanie aktualizacji wysyła używaną wersję i nic, co identyfikowałoby
Ciebie lub Twojego Maca. Aktualizacje i silnik torrentowy są dostarczane
jako podpisane archiwa i przed instalacją weryfikowane podpisem Ed25519.

Plakietka `downloads` na górze sumuje każde pobranie każdego pliku wydania —
obrazy dysku dla Apple Silicon i Intela razem z buildami zip. Liczy się każde
pobranie, więc Mac, na który ktoś ręcznie ściągnął pięć wersji, znaczy pięć:
aplikacja trafiła tam pięć razy. Aktualizacji automatycznych w tej liczbie nie
ma, bo updater bierze je z hop.tools i nigdy nie dotyka plików wydania; nie ma
też plików podpisu, które idą razem z zipem. Liczy sam GitHub, plik po pliku,
więc do uzyskania tej liczby nic o tobie nie jest mierzone: aplikacja nie
wysyła żadnego identyfikatora, a żaden log tej strony do niej nie wchodzi.

## Uprawnienia

Hop prosi o uprawnienie dopiero wtedy, gdy naprawdę używasz funkcji, która go
potrzebuje; okno ustawień wymienia je wszystkie z bieżącym stanem:

- **mikrofon** – zezwól na dostęp do mikrofonu w ustawieniach macOS, aby sprawdzić poziom

- **sieć – hop.tools** – sprawdzanie i pobieranie aktualizacji oraz dwa
  opcjonalne pomocniki (silnik torrentów i archiwizator 7-Zip)
- **sieć – torrenty, test prędkości** – ruch do innych użytkowników przy włączonym
  module torrentów; test używa systemowego networkQuality wobec serwerów Apple
- **dostępność** – wklejanie do aplikacji pod spodem, menedżer okien i blokada
  klawiatury
- **nagrywanie ekranu** – rozpoznawanie tekstu przy zaznaczaniu obszaru, zrzuty
  ekranu oraz lupa i rozmycie na warstwie rysowania; próbnik koloru go nie
  potrzebuje
- **powiadomienia** – alarm minutnika i ukończony torrent
- **filtr sieciowy** – raz, dla dostępu do sieci: macOS prosi cię o zgodę na filtr Hopa w ustawieniach systemowych; to, co widzi, zostaje na tym Macu
- **hasło administratora** – raz, dla trybu zamkniętej klapy (pmset działa tylko
  jako root)
- **otwieraj przy logowaniu** – wyłączone, dopóki sam nie włączysz

Nic nie jest proszone dla modułu, którego nie włączyłeś. Jedyna prośba, jaka może pojawić się przy starcie, to filtr sieciowy, raz, po aktualizacji, która przynosi blokowanie ruchu: ten moduł jest domyślnie włączony. Bez analityki, bez telemetrii, bez kont, bez raportów awarii: z
hop.tools aplikacja łączy się tylko po to, by zapytać, czy jest nowsza
wersja – i pobrać ją albo jednego z dwóch opcjonalnych pomocników, jeśli się
zgodzisz. Cała reszta zostaje na tym Macu: historia schowka, zmierzony czas,
lista zadań, rozpoznany tekst i pobrane kolory.

Każde uprawnienie powyżej jest po to, żeby funkcja działała – i po nic więcej.
Nie musisz w to wierzyć: Hop jest open source, a kodu, który miałby cokolwiek
zbierać, po prostu nie ma – przeczytaj go w tym repozytorium. Okno ustawień
aplikacji ma sekcję «uprawnienia aplikacji» z tą samą listą i aktualnym stanem
każdego z nich.

Aktualizacja do 1.10.0 raz czyści wszystkie uprawnienia i prosi o nie ponownie.
Uprawnienie należy do podpisu, a podpis Hopa zmienił się, gdy podpisało go
Apple: nadane staremu podpisowi wciąż były na liście, ale już nie działały.
Od 1.10.0 przetrwają aktualizację.

Strona: [hop.tools](https://hop.tools)

## Za darmo – i dlaczego

Hop jest całkowicie darmowy: bez okresu próbnego, bez wersji pro, bez zakupów w
aplikacji. Bez reklam, bez zbierania danych, bez kont – nie ma czego
monetyzować ani czego sprzedawać. To projekt osobisty: zrobiłem Hopa dla
siebie, używam go codziennie i po prostu się nim dzielę. Jeśli się przyda,
przekaż go dalej. A jeśli chcesz się dołożyć, jest teraz sposób, by wesprzeć
Hopa – po prostu prezent, bez niczego w zamian.

## Budowanie ze źródeł

Swift Package Manager, macOS 14+, bez zewnętrznych zależności:

```bash
git clone https://github.com/antonyshakirov/hop.git
cd hop
swift build
./scripts/build-app.sh
```

Proces developerski, pipeline wydań i specyfikacja zachowania znajdują
się w [docs/development.md](../development.md) i
[docs/spec.md](../spec.md).

## Wesprzyj projekt

Trzy sposoby, każdy mile widziany:

- **[Wesprzyj Hopa wpłatą](https://web.tribute.tg/d/Nvk)** – idzie prosto w nowe
  funkcje i poprawki. Dobrowolnie, bez nagród, bez niczego za opłatą: każdy moduł
  jest taki sam dla wszystkich.
- **[Daj repo gwiazdkę](https://github.com/antonyshakirov/hop/stargazers)** – to
  po gwiazdkach znajdują go inni.
- **[Otwórz issue](https://github.com/antonyshakirov/hop/issues)** – zgłoszenie
  błędu albo pomysł są warte tyle samo.

## Autor i licencja

Stworzone przez [Antona Shakirova](https://www.antonshakirov.com/en).
Wydane na [licencji MIT](../../LICENSE): używaj i modyfikuj swobodnie,
zachowując informację o prawach autorskich – podawanie aplikacji za
własną pracę to naruszenie licencji.
