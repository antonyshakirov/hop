<div align="center">

<img src="../../assets/icon/hop-icon-app.svg" width="96" alt="Hop-App-Icon – Asterisk aus vier Linien">

# Hop

**2.6.3**

- Zwischenablage: Eine ausgeklappte Liste lässt sich jederzeit wieder einklappen.
- Monitor: Auf Apple Silicon stammt die Prozessortemperatur von den Kernsensoren, genau wie im Kühlungsfenster. Die Grafik hat einen eigenen Messwert.
- Monitor: Die Zeile „Disk“ kann freien statt belegten Speicherplatz anzeigen.

**2.6.2**

- Einrichtungsassistent: „Überspringen“ führt zu einer Übersicht mit allem, was aktiviert ist, und der neue Schritt für Tastenkürzel hat einen Hauptschalter, sodass sich die Panel-Taste ausschalten lässt.
- Einstellungen → Automatisierung verbindet einen KI-Agenten (Claude Code, Codex, Cursor, VS Code und andere Programme): Hop zeigt den fertigen Befehl bzw. den Konfigurationsblock, und der Agent kann dann Timer stellen, Aufgaben anlegen und den Tracker einschalten. Das läuft über hopctl mcp, einen MCP-Server.
- Tracker: Der Verlauf lässt sich als CSV oder JSON exportieren.
- Einstellungen und Handbuch lassen sich durchsuchen. Neu ist außerdem eine Palette für Befehle.
- Kleinigkeiten: Namen im Ablagefach passen unter ihre Symbole, und die Brücke für Agenten belastet den Prozessor weniger.

**2.6.1**

- Der Deckelmodus hält den Mac wach, auch wenn eine andere App den Ruhezustand wieder erlaubt.
- Der Monitor zeigt, wie viele CPU-Kerne ausgelastet sind, zum Beispiel 8/10.
- Timer: Nach Ablauf lassen sich in der Mitteilung 5 Minuten hinzufügen. Der Tracker zeigt deine Serie aktiver Tage.
- Shift-Klick öffnet einen Zwischenablage-Eintrag, das Regal nimmt Dateien und Ordner auf. Ausgeblendete Module kehren an ihren alten Platz zurück. Screenshots: Unschärfe-Leiste bleibt immer sichtbar.

**2.6.0**

- Neues Modul Teleprompter: zeigt Text zum Ablesen über dem Bildschirm, während du streamst oder präsentierst.
- Fehler bei geschlossenem Deckel und Kühlung behoben.
- Die Deinstallation entfernt Apps aus dem App Store: Hop fragt nach dem Administratorpasswort statt nach Festplattenvollzugriff.
- Weitere kleine Fehler behoben.

**2.5.10**

- Der Deckelmodus bleibt an, wenn du den Deckel wieder öffnest, egal wie lange er zu war.

**2.5.9**

- Der Deckelmodus bleibt an, bis du ihn ausschaltest, seine Zeit abläuft oder der Mac schläft oder sich abschaltet.
- Das Menü zum Entfernen eines Torrents passt in eine Zeile. Der Kühlhinweis erscheint nur nach einem manuellen Lüftermodus.

**2.5.8**

- Befehle von KI-Agenten erreichen immer Hop, auch wenn daneben eine Testversion von Hop installiert ist.

**2.5.7**

- Bei zugeklapptem Deckel und dunklem Bildschirm gehen Awake und Deckelmodus nicht mehr nach etwa anderthalb Minuten aus. Schaltet ein Schutz den Deckelmodus ab, läuft Awake weiter.

**2.5.6**

- Den Audiomixer starten und Hop Mix stoppen hält Hop nicht mehr an. Der Mixer zeigt den Start ab dem Klick.

**2.5.5**

- Bedienelemente reagieren beim Klick: Deckeltaste, Kühlmodi, VPN, Netzwerkfilter, Tastatursperre, Start bei Anmeldung und das Stoppen des Speedtests. Eine abgelehnte Änderung springt mit ihrem Grund zurück.
- Apps entfernen, den Papierkorb leeren, ein Update installieren und Fenster anordnen halten Hop nicht mehr an.

**2.5.3**

- Eigene Plugins: Pakete in den Einstellungen importieren. Jedes Plugin startet deaktiviert und fragt vor dem Ausführen nach Zugriff.
- Kühlmodi werden bei der Auswahl angewendet; der Monitor zeigt den bestätigten Modus. Macs ohne Lüfter weisen darauf hin.
- Deckelschalter und Awake-Timer arbeiten unabhängig voneinander.
- Zwischenablageeinträge zeigen beim Darüberfahren Text oder Bilder. Der Kurzbefehl ist standardmäßig deaktiviert.

[SDK](../plugins/sdk-v1.md) · [eigenes Plugin erstellen](../plugins/authoring.md)

**Ein winziger Menüleisten-Begleiter für macOS: Timer, Zeiterfassung,
Aufgabenliste, Wachhalten, Systemmonitor, Zwischenablage-Verlauf,
Dateikonverter, Fenstermanager, ein leichter Torrent-Client, Bildschirmfotos,
Zeichnen auf dem Bildschirm, Texterkennung und mehr. Du schaltest ein, was du
brauchst, und verteilst es auf bis zu vier Tabs am Symbol. Ein Klick – und
alles, was du brauchst, ist sofort zur Hand.**

[![Latest release](https://img.shields.io/github/v/release/antonyshakirov/hop)](https://github.com/antonyshakirov/hop/releases/latest)
[![Downloads](https://img.shields.io/endpoint?url=https%3A%2F%2Fhop.tools%2Fapi%2Fhop%2Fdownloads&color=ffd60a)](https://hop.tools/api/hop/downloads)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../../LICENSE)
![Platform](https://img.shields.io/badge/macOS-14%2B-black)
[![Stars](https://img.shields.io/github/stars/antonyshakirov/hop?style=social)](https://github.com/antonyshakirov/hop/stargazers)

[Local verification](../local-verification/README.md)

<a href="https://trendshift.io/repositories/213776"><img src="https://trendshift.io/api/badge/trendshift/repositories/213776/daily?language=Swift" alt="Trendshift: Swift repository of the day" width="250" height="55"></a>

⭐ Hop braucht 225 Sterne, um in den offiziellen Homebrew-Katalog zu kommen, und jeder Stern bringt ihn näher ans Ziel.

📣 Folge Hop auf [Instagram](https://www.instagram.com/hop.tools/) und [X](https://x.com/hoptools).

[![Support the project](https://img.shields.io/badge/support%20the%20project-555?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0iI0ZGNDUzQSI%2BPHBhdGggZD0iTTEyIDIxLjM1bC0xLjQ1LTEuMzJDNS40IDE1LjM2IDIgMTIuMjggMiA4LjUgMiA1LjQyIDQuNDIgMyA3LjUgM2MxLjc0IDAgMy40MS44MSA0LjUgMi4wOUMxMy4wOSAzLjgxIDE0Ljc2IDMgMTYuNSAzIDE5LjU4IDMgMjIgNS40MiAyMiA4LjVjMCAzLjc4LTMuNCA2Ljg2LTguNTUgMTEuNTRMMTIgMjEuMzV6Ii8%2BPC9zdmc%2B)](https://web.tribute.tg/d/Nvk)

[Bahasa Indonesia](README.id.md) · **Deutsch** · [English](../../README.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Türkçe](README.tr.md) · [Tiếng Việt](README.vi.md) · [Русский](README.ru.md) · [Српски](README.sr.md) · [עברית](README.he.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [ไทย](README.th.md) · [한국어](README.ko.md) · [中文](README.zh.md) · [日本語](README.ja.md)

<img src="https://hop.tools/screens/de/overview.webp" width="360" alt="Hop-Panel – Menüleisten-Timer mit Punktmatrix-Anzeige, Presets und Arbeits-Pausen-Zyklen">

</div>

Hop lebt in der Menüleiste deines Mac und ersetzt eine Handvoll kleiner
Utilities: einen Timer im Pomodoro-Stil, eine Zeiterfassung mit Aufgabenliste,
einen Schlafblocker à la caffeinate, einen Systemmonitor, einen
Zwischenablage-Manager, einen Drag-and-drop-Dateikonverter, einen
Fenster-Snapper, eine App-Firewall und einen leichten Torrent-Client – eine leichtgewichtige
native App, deren Module du auf bis zu vier Tabs am Symbol verteilst.


## Download

- **[Hop.dmg](https://github.com/antonyshakirov/hop/releases/latest/download/Hop.dmg)** – öffnen und `Hop.app` in den Programme-Ordner ziehen (empfohlen)
- Homebrew: `brew install --cask antonyshakirov/tap/hop`
- `Hop-x.y.z.zip` – dieselbe App als einfaches Archiv (wird vom eingebauten Updater verwendet); siehe das [neueste Release](https://github.com/antonyshakirov/hop/releases/latest)
- Schneller Mirror: [hop-dl.b-cdn.net/products/hop/Hop.dmg](https://hop-dl.b-cdn.net/products/hop/Hop.dmg)

Hop ist mit einer Apple Developer ID signiert und von Apple notarisiert,
macOS öffnet es also wie jede andere App. Der Quellcode ist öffentlich, und
integrierte Updates werden mit Ed25519 verifiziert. Benötigt macOS 14 oder
neuer.

### 2.4.6

### 2.4.5

- Menüleiste: Speicherplatz, Arbeitsspeicher, Akku und weitere Werte auswählen
- Einstellungen: Module sind nach Funktion gruppiert
- Panel: passende Höhe für jeden Tab

### 2.4.4

- Zeiterfassung: die Dauer gespeicherter Sitzungen lässt sich wieder per Tastatur bearbeiten.
- Zeitfelder erlauben nur Ziffern und Doppelpunkte. Text und Platzhalter sind gleich ausgerichtet.

### 2.4.3

- Torrents: nicht ausgewählte Dateien werden nicht mehr erstellt oder verändert.
- Zeiterfassung: beim Ändern der Dauer bleibt der genaue Sitzungsbeginn erhalten.

### 2.4.1

- Ein erneuter Klick auf das Menüleistensymbol blendet das Panel aus.
- Zahlenfelder behalten Eingaben beim Wechsel zwischen Einstellungen.
- Bei einem Tab wird die Zeile für Einstellungen und Beenden ausgeblendet. Beide Aktionen bleiben im Rechtsklickmenü des Symbols.

### 2.3.2

- Systemmonitor: speicher und grafiklast lösen den problem-hinweis in der menüleiste aus, die grafiklast hat eigene schwellen.
- Wach: die sitzung und der betrieb mit geschlossenem deckel kommen nach einem update zurück.

### 2.3.1

- Mit zwei bildschirmen bleibt das panel an der menüleiste, wenn sein inhalt höher als der bildschirm ist.

### 2.3.0

- Hop findet und entfernt die reste von apps, die nicht vollständig gelöscht wurden.
- macOS 27: bessere kompatibilität.
- Zwischenablage: per rechtsklick lässt sich ein eintrag als datei sichern.
- Torrents: einzelne datei eines torrents entfernen, und ein rechtsklick auf eine zeile öffnet ein menü.
- Traffic-sperre: ein filterschalter im fenster.
- Weitere fehlerbehebungen und verbesserungen.

### 2.2.1

- Das Modul „Traffic-sperre“ zeigt beim Neustart des Filters kein Fenster mehr an.

### 2.2.0

- Neues Modul „Traffic-sperre“: sieh, welche Programme wohin ins Netz gehen, und sperre mit einem Klick ein ganzes Programm oder nur eine seiner Adressen.
- Hop ist an macOS 27 angepasst.
- Texterkennung: Das erste Lesen nach einem Update geht sofort, und eine Einstellung entscheidet, ob danach ein Fenster aufgeht.
- Der Geschwindigkeitstest lässt sich vorzeitig beenden.

### 2.1.8

- fehlerbehebungen

## Funktionen

### Bereiche

Das Symbol fasst bis zu vier Tabs, und du ziehst jedes Modul in den Tab
deiner Wahl – den Timer auf den einen, den Monitor auf den anderen, selten
Genutztes zur Seite. Der Ein-Aus-Knopf neben einem Modul schaltet es
ab: es behält seinen Platz, läuft aber nicht mehr – keine Taste, kein Zeichen,
nichts im Hintergrund.

### Timer & Zyklen

Ein Punktmatrix-Countdown, den du mit einer einzigen Geste stellst: Ziffern
ziehen, die Zeit wie an einer Mikrowelle eintippen oder ein Preset wählen.
Arbeits-Pausen-Zyklen (25/5 Pomodoro, 52/17, 90/15 – oder deine eigenen), eine
Stoppuhr, ein Stash, der einen laufenden Timer aufbewahrt, während du einen
anderen ausprobierst, und ein Endalarm, der auf Wunsch auch deine Medien
pausiert. Läuft der Countdown ab, ertönt ein einzelner Ton und die Ziffern
pulsieren, bis du zurücksetzt.

<div align="center">
<img src="https://hop.tools/screens/de/timer.webp" width="420" alt="Hop – Timer & Zyklen">
</div>

→ [Pomodoro timer for Mac](https://hop.tools/features/pomodoro-timer/)

### Zeiterfassung & To-dos

Aufgaben lassen sich in Projekten gruppieren, jedes mit eigener Summe, und ein
Schalter über der Liste zeigt heute, diese Woche oder alles. Eine laufende
Aufgabe zählt den Abschnitt, in dem man gerade steckt, von null an; das ✓
daneben schließt ihn, und in der Zeile steht wieder die Summe des Zeitraums.
Öffne eine Aufgabe, und alle ihre Zeitabschnitte stehen da: Dauer oder
Zeitpunkt ändern, eine Sitzung nachtragen oder eine löschen – Handkorrekturen
stehen in derselben Liste, damit die Zeilen zur Summe darüber passen. Läuft
eine zu lange, erinnert dich nach acht Stunden ein Banner. Daneben liegt eine
eigene To-do-Liste, in der Erledigtes nach unten wandert.

Mehrere Aufgaben können gleichzeitig laufen, und in der Menüleiste steht die
zuletzt gestartete Uhr.

Klick eine Aufgabe an, und die Zeile klappt auf: der ganze Text in der
ersten Zeile, darunter eine Beschreibung, ein Stern für Favoriten. Ein To-do
kann eine Erinnerung tragen – Tag, Uhrzeit und beliebige Wochentage zum
Wiederholen –, und Hop meldet sich: Banner mit „später“ und „erledigt“, Ton,
Zeichen in der Menüleiste, jedes einzeln abschaltbar.

**Auch dein KI-Agent kann Aufgaben anlegen.** Die Liste ist eine schlichte
JSON-Datei, und Hop übernimmt Änderungen im laufenden Betrieb – so kann ein
Agent, ein Skript oder du selbst im Texteditor eine Aufgabe anhängen und
zusehen, wie sie erscheint. Hop führt zudem Befehle aus einer Datei aus und
versteht `hop://`-Links – derselbe Agent oder ein Kurzbefehl um so einen Link
herum kann einen Timer starten, eine Aufgabe mit Erinnerung anlegen oder
abfragen, was gerade läuft. Siehe [docs/automation.md](../automation.md).

<div align="center">
<img src="https://hop.tools/screens/de/tracker.webp" width="420" alt="Hop – Zeiterfassung & To-dos">
</div>

→ [Time tracker for Mac](https://hop.tools/features/time-tracker/)

### Kein Schlaf

Hält den Mac von 15 Minuten bis ∞ wach. „Bildschirm bleibt an“ lässt auch das Display eingeschaltet.

Die Deckeltaste schaltet den Betrieb bei geschlossenem Deckel unabhängig von Awake um. sie wählt weder ∞ noch ändert sie den Timer. Bernstein bedeutet aktiv.

Bei geschlossenem Deckel endet der Modus nach dem System-Ruhezustandstimer, wenn keine App den Mac wach hält. danach entscheidet macOS über den Schlaf; der Lüftermodus bleibt bestehen.

Der Modus läuft über einen Hintergrunddienst, der einmal in den Systemeinstellungen erlaubt wird. der Dienst stellt Schlaf und Lüftersteuerung selbst wieder her: bei 10% Akku ohne Netzstrom, bei einer Hitzewarnung von macOS, sofort nach dem Beenden oder Absturz von Hop und nach 90 Sekunden, wenn Hop nicht mehr reagiert.

Updates warten, bis Deckelmodus und manuelle Lüftersteuerung aus sind. den Mac auf eine feste, belüftete Fläche stellen.

<div align="center">
<img src="https://hop.tools/screens/de/awake.webp" width="420" alt="Hop – Kein Schlaf">
</div>

→ [Keep your Mac awake](https://hop.tools/features/keep-mac-awake/)

### Systemmonitor

CPU- und GPU-Last samt Temperatur, Speicher und Swap, Netzwerk, Festplatte,
Batteriezustand und Leistungsaufnahme – Live-Werte mit Sparkline-Diagrammen,
Farbschwellen, die du selbst festlegst, °C/°F und einer Uptime-Zeile. Die
Messwerte kommen direkt von macOS und aktualisieren sich nur, solange der Tab
geöffnet ist. Die Speicherzeile warnt auch, wenn viel Speicher auf der Platte
gelandet ist, und nicht erst, wenn macOS selbst Knappheit meldet.

<div align="center">
<img src="https://hop.tools/screens/de/system.webp" width="420" alt="Hop – Systemmonitor">
</div>

→ [System monitor for Mac](https://hop.tools/features/system-monitor/)

kühlung: automatisch / maximum / feste drehzahl / nach temperatur. Manuelle Steuerung ist auf kompatiblen Macs mit Lüftern verfügbar.

Ein vom Administrator genehmigter Dienst steuert Lüfter und schützt Sitzungen bei geschlossenem Deckel.

Updates warten, bis Deckelmodus und manuelle Lüftersteuerung aus sind. den Mac auf eine feste, belüftete Fläche stellen.

### Zwischenablage-Verlauf

Die letzten 100 (bis zu 300) kopierten Einträge – Text, Bilder und Dateien –
ein Klick zum erneuten Kopieren oder zum direkten Einfügen in die vorherige
App. Kopierte Dateien werden mit Namen gemerkt (mehrere zeigen sich als
„Name +N“), und beim Einfügen kommt die eigentliche Datei zurück. Passwörter
und andere verdeckte Eingaben werden niemals gespeichert.

Das Kürzel zum Öffnen des Verlaufs ist standardmäßig aus. Lege es unter Einstellungen → Kurzbefehle fest. ⌘1–⌘9 kopiert einen treffer; pfeiltasten und enter wählen und kopieren. Escape schließt das fenster.

<div align="center">
<img src="https://hop.tools/screens/de/clipboard.webp" width="420" alt="Hop – Zwischenablage-Verlauf">
</div>

→ [Clipboard history for Mac](https://hop.tools/features/clipboard-history/)

### Dateikonverter

Zieh einen Stapel Bilder, PDFs, Videos oder Audiodateien auf das Panel: JPEG,
PNG, HEIC, AVIF und WebP als Ausgabe; PDF-Komprimierung; HEVC-
Videoverkleinerung mit einer ehrlichen Live-Größenschätzung, bevor du
konvertierst. Alles wird lokal verarbeitet. Video lässt sich beim Konvertieren
auch neu rahmen – 9:16, 4:5, Quadrat oder 16:9, beschnitten, mit Balken oder
auf einer unscharfen Kopie –, und die Komprimierung hat eine eigene Stufe,
sodass die vorher genannte Größe auch die tatsächliche ist.

Eine Taste richtet den Clip auf sein Ziel aus – reels, feed, tiktok, shorts
oder youtube – und setzt Bildformat, Auflösung und Kompression nach der
Empfehlung der Plattform, mit der resultierenden Bitrate neben dem Regler. MKV
und WebM werden zuerst in MP4 umgepackt (macOS öffnet beide nicht), von einem
kleinen Helfer, der einmalig lädt. Pages-, Numbers- und Keynote-Dokumente
exportieren die Apps selbst, stapelweise: als PDF oder als docx, xlsx und
pptx.

Auch Webseiten lassen sich umwandeln: eine Adresse einfügen oder eine
gespeicherte Seite ablegen, heraus kommt PDF, docx, Markdown, RTF oder reiner
Text.

<div align="center">
<img src="https://hop.tools/screens/de/converter.webp" width="480" alt="Hop – Dateikonverter">
</div>

→ [File converter for Mac](https://hop.tools/features/file-converter/)

### Fenstermanager

Fenster mit einem Klick auf ein Zonensymbol oder per ⌃⌥-Hotkey auf Hälften,
Viertel, Drittel und die Mitte einrasten – ganz ohne zusätzliche App.

<div align="center">
<img src="https://hop.tools/screens/de/windows.webp" width="420" alt="Hop – Fenstermanager">
</div>

→ [Window manager for Mac](https://hop.tools/features/window-manager/)

### Torrents

Ein leichter BitTorrent-Client im selben Panel: Zieh eine .torrent-Datei
hinein oder füge einen magnet-Link ein, wähle genau die Dateien aus, die du
laden willst – vor oder sogar während des Downloads –, pausiere, setze fort
und seede, auf Wunsch mit automatischem Stopp bei Ratio 1.0. Das Modul ist
standardmäßig deaktiviert; beim Aktivieren wird die Open-Source-Engine als
kleiner separater Download (~26 MB, signaturgeprüft) geholt, die nur über
einen lokalen Port mit Hop spricht. Hop kann außerdem zur Standard-App für
.torrent-Dateien und magnet-Links werden.

<div align="center">
<img src="https://hop.tools/screens/de/torrents.webp" width="420" alt="Hop-Torrents – leichter BitTorrent-Client im Menüleisten-Panel">
</div>

→ [Lightweight torrent client for Mac](https://hop.tools/features/torrent-client/)

### Dateiarchive

Die Zeile des Moduls öffnet ein Fenster, und dort wird abgelegt – ⌘V geht auch,
mehrere Dateien auf einmal. Was du hinzufügst, wartet in einer Liste, bis du auf
den Knopf drückst: Archive werden entpackt, alles andere wird zu einem Archiv.
Das Ergebnis landet standardmäßig auf dem Schreibtisch, wahlweise neben dem
Original oder in einem eigenen Ordner. Unterstützt sind zip, rar, 7z, tar,
tar.gz, tar.bz2, tar.xz und gz; für rar und 7z lädt beim ersten Mal ein kleiner,
signaturgeprüfter Helfer (~6 MB). Hop entpackt rar, erstellt es aber nie – das
Format ist proprietär. «Hop als Standard für Archive» in den Einstellungen
bietet nur rar an, solange keine Apple-App zuständig ist, und kann rar von
Fremd-Apps zurückholen; zip, 7z und die nativen Formate bleiben beim
Archivierungsprogramm. Es funktioniert auch mit verstecktem Modul, und die Karte
zeigt den echten Stand, behauptet also nie eine Zuständigkeit, die der Finder
längst weitergegeben hat. Ein Doppelklick auf ein Archiv im Finder entpackt es
direkt neben der Datei, in einem eigenen kleinen Fortschrittsfenster, und ein
fehlgeschlagener Lauf lässt nichts Verstecktes zurück. Dateien, die Hop öffnet,
tragen ein eigenes Symbol mit dem Format darauf, sodass ein Ordner davon auf
einen Blick lesbar ist.

<div align="center">
<img src="https://hop.tools/screens/de/archives.webp" width="480" alt="Hop – Dateiarchive">
</div>

→ [Unzip rar, 7z and zip on your Mac](https://hop.tools/features/archive-manager/)

### Dokumente

Der Konverter kann jetzt Dokumente: markdown → PDF, von Hop selbst gesetzt,
Word-Dateien (.docx, .doc, .rtf) → PDF oder markdown, und der Text eines PDFs
als markdown – eine gescannte Seite liest Apples Vision. Nativ und offline,
ohne mitgeliefertes Office-Paket und ohne Download.

→ [Document conversion on Mac](https://hop.tools/features/file-converter/)

### Farbpipette

Nimm mit der Systemlupe jede Farbe vom Bildschirm auf: sie bleibt in einer
Liste, jede Zeile mit hex, rgb und hsl in eigener Spalte – ein Klick kopiert
genau diese Schreibweise. Die Reihenfolge ändert sich nie unter dem Zeiger,
Listenlänge und sichtbare Zeilen sind einstellbar, und eine Berechtigung für
Bildschirmaufnahmen braucht es nicht: die Lupe liefert genau eine Farbe.

<div align="center">
<img src="https://hop.tools/screens/de/colors.webp" width="420" alt="Hop – Farbpipette">
</div>

→ [Color picker for Mac](https://hop.tools/features/color-picker/)

### Texterkennung

Rahme einen Bereich des Bildschirms ein oder zieh ein Bild ins Fenster und füge
eines mit ⌘V ein: Text und QR-Codes darin erscheinen in einem Fenster, das man
lesen, bearbeiten und daraus kopieren kann, und landen zugleich im Verlauf der
Zwischenablage. Zeilenumbrüche bleiben erhalten, sodass eine Tabelle oder ein
Code-Schnipsel lesbar bleibt. Erkannt wird mit Apples Vision, komplett auf
diesem Mac.

Enthält ein Ergebnis eine Web-Adresse, erscheint die Schaltfläche «Link
öffnen»: der Link aus einem QR-Code auf einer Rechnung öffnet sich direkt im
Browser, ganz ohne Telefon. Nur Web-Adressen: ein gescannter Code ist fremde
Eingabe, deshalb bleiben Telefonnummer, WLAN-Passwort oder Visitenkarte
einfacher Text.

<div align="center">
<img src="https://hop.tools/screens/de/recognition.webp" width="480" alt="Hop – Texterkennung">
</div>

→ [Text recognition for Mac](https://hop.tools/features/text-recognition/)

→ [Scan a QR code on your Mac](https://hop.tools/features/scan-qr-code-on-mac/)

### Bildschirmfotos

Rahme einen Bereich ein, nimm das Fenster unter dem Zeiger oder den ganzen
Bildschirm auf – der Editor öffnet sich mit dem fertigen Bild. Markiere es mit
Stift, Marker, Pfeilen, Formen, nummerierten Schritten und Text, verbirg, was
niemand sehen muss, hinter Weichzeichner oder Mosaik – oder zeichne alles weich
AUSSER der Stelle, auf die du zeigst. Dann sicherst du die Datei oder kopierst
sie in die Zwischenablage.

Derselbe Ausschnitt lässt sich mit einer Taste erneut aufnehmen – genau das
braucht eine Serie vom selben Bildschirm meistens. Ein Bild lässt sich für eine
Seite einkleiden: Hintergrund, Luft ringsum, runde Ecken, Schatten, eine
Browserleiste – und ein eigenes Wasserzeichen, als Text oder Bild.

<div align="center">
<img src="https://hop.tools/screens/de/shot.webp" width="480" alt="Hop – Bildschirmfoto-Editor">
</div>

→ [Screenshots on Mac](https://hop.tools/features/screenshots/)

### Über den Bildschirm zeichnen

Zeichne während eines Anrufs, einer Aufnahme oder einer Durchsicht direkt auf
den Bildschirm: Stift, breiter Marker, unter dem der Text lesbar bleibt, Pfeile,
Formen und nummerierte Schritte. Verblassende Tinte verschwindet ein paar
Sekunden nach dem Absetzen von selbst, du musst also nicht mitten im Satz
aufräumen. Die Lupe und die Weichzeichnung arbeiten auch auf dem laufenden
Bildschirm: ein Detail vergrößern, damit es alle im Anruf sehen, oder einen
Namen abdecken, der dort nicht hingehört.

Ein Schalter gibt die Klicks an die Apps darunter zurück, während die
Markierungen stehen bleiben – so arbeitest du weiter und hast deine Notizen vor
Augen. «Sichern» und «Kopieren» nehmen den Bildschirm samt Zeichnung auf.
Andere sehen die Markierungen, wenn du den ganzen Bildschirm teilst; ein
einzelnes geteiltes Fenster setzt macOS allein zusammen, und keine Ebene kann
sich dazugesellen.

<div align="center">
<img src="https://hop.tools/screens/de/annotate.webp" width="480" alt="Hop – Zeichnen auf dem Bildschirm">
</div>

→ [Draw on your screen](https://hop.tools/features/draw-on-screen/)

### Tastatursperre

Tippe 1, 5 oder 15 Minuten – oder ∞ – und die ganze Tastatur reagiert nicht
mehr, zum Abwischen, ohne den Mac herunterzufahren oder den Deckel zu
schließen. Eine Abdeckung erklärt, was los ist, und das Menüleisten-Symbol wird
zur Tastatur. Vier Wege hinaus: der Knopf auf der Abdeckung, der Knopf im
Panel, das Öffnen des Panels oder esc + shift fünf Sekunden halten. Ein kurzer Druck
auf die Ein-/Aus-Taste wird ebenfalls geschluckt; langes Halten schaltet den
Mac weiterhin aus, denn das macht die Hardware.

<div align="center">
<img src="https://hop.tools/screens/de/keyboard.webp" width="480" alt="Hop – Tastatursperre">
</div>

→ [Lock your Mac keyboard](https://hop.tools/features/keyboard-lock/)

### Geschwindigkeitstest

Ein Tippen misst die Verbindung mit macOS' eigenem networkQuality gegen Apples Server – Download, Upload und Reaktionszeit, das letzte Ergebnis bleibt in der Zeile stehen.

<div align="center">
<img src="https://hop.tools/screens/de/speed.webp" width="420" alt="Hop – Geschwindigkeitstest">
</div>

→ [Internet speed test for Mac](https://hop.tools/features/internet-speed-test/)

### Das Symbol in der Menüleiste

Auf dem Symbol sitzen kleine Marken: die laufende Zeit, der Schlafschutz, eine
ausgelöste Erinnerung, ein Punkt solange ein VPN steht (orange, wenn nichts mehr
durchkommt), und Pfeile solange Torrents laufen – farbig oder monochrom, jede einzeln
abschaltbar. Hops eigene Fenster erscheinen im Dock, solange sie offen sind, ein Klick
holt eines zurück statt das Panel zu öffnen, und mit dem letzten Fenster verschwindet
das Symbol wieder.

### Themes, Kurzbefehle und der abgesicherte Modus

Dunkles und helles Theme mit Filmkorn-Textur, globale Kurzbefehle, Start bei der Anmeldung und ein abgesicherter Modus, der die App aus einer Absturzschleife holt – alles in einem Einstellungsfenster.

<div align="center">
<img src="https://hop.tools/screens/de/settings.webp" width="480" alt="Hop – Einstellungen">
</div>

### VPN

Jedes VPN, das dein Mac kennt, mit je einem Schalter – von welchem Anbieter auch
immer. Hop liest die Liste direkt aus den Systemeinstellungen: ein gestern
installierter Client erscheint von selbst, ein entfernter verschwindet. Hier gibt
es nichts hinzuzufügen oder einzurichten, und auf Unterstützung für einen
bestimmten Anbieter muss niemand warten.

Schalte einen Tunnel ein und aus, ohne etwas zu öffnen. Solange einer steht,
sitzt ein kleiner Punkt in der Ecke des Menüleisten-Symbols, neben den übrigen
Anzeigen – sichtbar auch bei geschlossenem Panel: grün, solange etwas durchgeht,
orange, wenn der Tunnel an ist, aber nichts zurückkommt. Eine still gestorbene
Verbindung sieht damit nicht mehr nach einer funktionierenden aus, und das Panel
zeigt, welche Zeile gemeint ist. Ein Klick auf den Namen öffnet das Fenster des VPN
selbst, wenn du es brauchst – um ein Land zu wählen oder eine Einstellung zu
ändern –, und sobald du es schließt, beendet Hop die App wieder. So sitzt sie nie
im Dock und in der Menüleiste herum, nur für einen Schalter, den du zweimal pro
Woche anfasst. Die Verbindung bleibt: den Tunnel hält das System, nicht die App.

In der Zeile steht, was der Client selbst meldet – sein Name und in Klammern, was
die Konfiguration hinzufügt, meist das Land. Aus der Serveradresse rät Hop das
Land nicht: das Adressregister sagt, wo ein Bereich registriert ist, nicht wo die
Maschine steht, und ein selbstsicher genanntes falsches Land ist schlimmer als
gar keins.

Der Punkt lässt sich in den Einstellungen abschalten – das Modul und seine Schalter arbeiten auch ohne ihn.

<div align="center">
<img src="https://hop.tools/screens/de/vpn.webp" width="420" alt="Hop – VPN-Schalter">
</div>

→ [VPN switcher for Mac](https://hop.tools/features/vpn-switcher/)

### Traffic-sperre

Sieh, welche Programme auf deinem Mac online gehen, und wohin – und blockiere jedes davon. Jedes Programm, das sich verbindet, erscheint mit den Adressen, die es erreicht hat. Ein Klick auf seine Bezeichnung trennt das ganze Programm vom Netz; öffne es, und eine einzelne Adresse lässt sich für sich blockieren – eine Lizenzprüfung zum Beispiel, während der Rest seines Datenverkehrs durchgeht. Eine Regel lässt sich schon festlegen, bevor ein Programm sich je verbindet: jede installierte App steht in der Liste, und eine Liste von Adressen aus einer Datei geladen (eine pro Zeile, oder eine Hosts-Datei) wird für alle Programme auf einmal blockiert. Die Zeile im Panel zählt die Blockaden; das Fenster dahinter hält den Rest, und eine Zeile bleibt an ihrem Platz, wenn du sie änderst.

Hop macht das mit dem Netzwerkfilter, den macOS genau für diese Aufgabe bereitstellt – derselben Art, die LuLu und Little Snitch nutzen. Beim ersten Mal fragt macOS in den Systemeinstellungen, ob du ihn erlauben willst. Der Filter entscheidet beim ersten Paket einer Verbindung und schaut nie hinein: er sperrt einen ganzen Server, nie eine einzelne Seite darauf, und Hop entschlüsselt nichts. Hält der Filter einmal an, bleibt das Internet an – nichts wird blockiert, bis er zurück ist –, und das Modul auszuschalten stoppt deine Blockaden, nicht das Internet.

Das Modul ist standardmäßig an und bleibt still: ohne Regeln geht alles durch. Bei neuen Verbindungen nachzufragen ist eine Einstellung – eingeschaltet, fragt eine Karte oben rechts nach einer Verbindung, die keine Regel abdeckt, für diese Adresse oder das ganze Programm.

<div align="center">
<img src="https://hop.tools/screens/de/network.webp" width="560" alt="Hop – Traffic-sperre: Programme, ihre Adressen, erlaubt und gesperrt">
</div>

→ [App firewall for Mac](https://hop.tools/features/app-firewall/)

### Programme

Ein Raster mit den Apps, die du den ganzen Tag öffnest – einen Klick entfernt,
ohne Umweg über den Programme-Ordner. Auf + drücken und auswählen oder aus dem
Finder hineinziehen; neun passen nebeneinander, bis zu acht Reihen.

Zieh ein Symbol, um es zu verschieben: eine gelbe Linie zeigt, zwischen
welche Symbole es rutscht, die übrigen rücken auf wie auf einem Home-Bildschirm.
Die Bearbeiten-Taste startet das Wackeln, jedes Symbol bekommt ein ✕, und das
Raster kann einen eigenen Namen bekommen; dort lassen sich auch die Namen unter
den Symbolen abschalten, wenn du deine Apps ohnehin erkennst. Du kannst
beliebig viele Raster anlegen – Arbeit auf einer Fläche, alles andere auf einer
zweiten – jedes mit eigenen Apps.

Raster entstehen und verschwinden dort, wo du die Module anordnest: in den
Einstellungen oder in der Modultabelle selbst, wo das ✕ am Chip eines Rasters es
endgültig löscht. Ein neues Raster ist leer und sagt das auch, bis du es
füllen.

<div align="center">
<img src="https://hop.tools/screens/de/apps.webp" width="420" alt="Hop – App-Raster">
</div>

→ [App launcher for Mac](https://hop.tools/features/app-launcher/)

### Apps entfernen

Leg eine App auf die Zeile oder wähle sie aus der Liste aller installierten – sie geht mitsamt allem, was sie an rund dreißig Stellen hinterlassen hat: application support, Caches, Einstellungen, Container, Launch Agents, Plug-ins, Quittungen und der Rest. Jede App in der Liste zeigt ihr Gewicht, Bundle und Daten getrennt. Eine App, die schon im Papierkorb liegt, wird trotzdem erkannt: die Kennung stammt aus dem Bundle dort oder wird aus den Resten erschlossen, die sie nennen.

Nichts wird gelöscht. Alles wandert in den Papierkorb, ein Fehler kostet also eine Wiederherstellung und keine Datei, und was macOS nicht herausgibt, wird mit Grund genannt statt stillschweigend übergangen.

<div align="center">
<img src="https://hop.tools/screens/de/uninstall.webp" width="480" alt="Hop – eine App mitsamt allem entfernen, was sie hinterließ">
</div>

Dasselbe Modul räumt auf, ohne etwas zu entfernen: jede App mit Cache, die größten zuerst; Installer in Downloads, auf dem Schreibtisch und in Dokumenten; Daten längst entfernter Apps; und der Papierkorb mit seiner Größe. Ein Häkchen nimmt einen ganzen Abschnitt. Was es bewusst in Ruhe lässt, steht ebenfalls da – ein Container, in dem Cache und Daten zusammenliegen, die zwanzig Gigabyte eines Messengers etwa: was davon entbehrlich ist, weiß nur die App selbst.

<div align="center">
<img src="https://hop.tools/screens/de/clean.webp" width="480" alt="Hop – Caches, Installer, Reste und den Papierkorb leeren">
</div>

→ [Uninstall apps on your Mac](https://hop.tools/features/app-uninstaller/)

### Klang

Audiogeräte wählen und ihre lautstärke regeln. Nur dieses mikrofon wird stummgeschaltet; apps mit einem anderen mikrofon sind nicht betroffen

Nimmt bis zu 10 sekunden auf. Stoppen, dann anhören. Die aufnahme bleibt bis zum schließen im speicher. Systemstandard folgt den in macOS gewählten geräten.

Mixer starten, um jede app getrennt zu regeln. jeder eingang bietet bis zu 200% verstärkung, entrauschen und bass. Hop Input in der app wählen, um den bearbeiteten mix zu nutzen. der mixer läuft nach dem schließen des fensters weiter; stoppen beendet die eingänge.

## Sprachen

Bahasa Indonesia, Deutsch, English, Español, Français, Italiano, Nederlands, Polski, Português, Türkçe, Tiếng Việt, Русский, Српски, עברית, العربية, فارسی, اردو, हिन्दी, ไทย, 한국어, 中文, 日本語 – die App folgt von Haus aus deiner Systemsprache.

## Unterstütze das Projekt

Hop ist kostenlos und bleibt es. Wenn es sich einen Platz in deiner Menüleiste
verdient hat, hilft ein freiwilliger Beitrag dabei, neue Funktionen zu bringen
und die bestehenden zu schleifen – er bezahlt die Zeit, sonst nichts.

**[→ Hop unterstützen](https://web.tribute.tg/d/Nvk)**

## Datenschutz – und warum die Berechtigungen unbedenklich sind

**Hop sammelt nichts. Jetzt nicht und später nicht.** Kein eigener Server, keine
Analytics, keine Telemetrie, keine Accounts, keine Crash-Reports. Jede
Berechtigung unten fragt macOS erst dann, wenn die Funktion, die sie braucht,
wirklich benutzt wird, und sie ist genau dafür da – nebenbei wird nichts
gesammelt. Du musst das nicht glauben: die App ist Open Source, den sammelnden
Code gibt es schlicht nicht. Suche in diesem Repository nach einem Tracking-SDK
oder einem Analytics-Aufruf – du wirst keinen finden.

Alles läuft lokal: kein Server, keine Analytics, keine Konten. Die App greift
nur auf das Netzwerk zu, um nach Updates zu suchen, wenn du den eingebauten
Speedtest startest und – falls du das Torrent-Modul aktivierst – um die
Engine einmalig zu laden und den Torrent-Verkehr selbst zu übertragen. Die
Update-Abfrage sendet die Version, die du nutzt – und nichts, was dich oder
deinen Mac identifiziert. Updates und die Torrent-Engine werden als signierte
Archive ausgeliefert und vor der Installation mit einer Ed25519-Signatur
verifiziert.

Das `downloads`-Badge oben zählt jeden Download jeder Release-Datei zusammen —
die Disk-Images für Apple Silicon und Intel samt den Zip-Builds. Jeder Download
zählt, ein Mac, auf den jemand fünf Versionen von Hand geladen hat, steht also
für fünf: Die App kam dort fünfmal an. Automatische Updates stecken nicht
darin, denn der Updater holt sie von hop.tools und rührt die Release-Dateien
nie an; die Signaturdateien, die einem Zip beiliegen, ebenso wenig. Gezählt
wird bei GitHub selbst, Datei für Datei, für diese Zahl wird also nichts über
dich gemessen — die App sendet keine Kennung, und kein Log dieser Seite fließt
hinein.

## Berechtigungen

Hop fragt eine Berechtigung erst dann ab, wenn die zugehörige Funktion wirklich
benutzt wird; das Einstellungsfenster listet alle mit ihrem aktuellen Stand auf:

- **mikrofon** – für die pegelprüfung mikrofonzugriff in den macOS-einstellungen erlauben

- **Netzwerk – hop.tools** – Updates suchen und laden, dazu die zwei
  optionalen Helfer (Torrent-Engine und 7-Zip-Archivierer)
- **Netzwerk – Torrents, Geschwindigkeitstest** – Verkehr zu anderen Teilnehmern
  bei eingeschaltetem Torrent-Modul; der Test nutzt macOS' networkQuality gegen
  Apples Server
- **Bedienungshilfen** – Einfügen in die App darunter, Fenstermanager und
  Tastatursperre
- **Bildschirmaufnahme** – die Texterkennung beim Einrahmen eines Bereichs,
  Bildschirmfotos sowie Lupe und Weichzeichnung auf der Zeichenebene; die
  Farbpipette braucht sie nicht
- **Mitteilungen** – der Timer-Hinweis und ein fertiger Torrent
- **Netzwerkfilter** – einmalig, für den Traffic-sperre: macOS bittet dich, Hops Filter in den Systemeinstellungen zu erlauben; was er sieht, bleibt auf diesem Mac
- **Administratorkennwort** – einmalig, für den Modus mit geschlossenem Deckel
  (pmset läuft nur als root)
- **Beim Anmelden öffnen** – aus, bis du es einschaltest

Nichts wird für ein Modul verlangt, das du nicht eingeschaltet hast. Die einzige Anfrage, die beim Start kommen kann, ist der Netzwerkfilter, einmalig, nach dem Update, das den Traffic-sperre bringt: dieses Modul ist standardmäßig an. Keine Analytics, keine Telemetrie, kein Account, keine
Crash-Reports: hop.tools wird nur kontaktiert, um zu fragen, ob es eine
neuere Version gibt – und um sie oder einen der zwei optionalen Helfer zu laden,
wenn du zustimmst. Alles andere bleibt auf diesem Mac: der Verlauf der
Zwischenablage, erfasste Zeit, die Aufgabenliste, erkannter Text und Farben.

Jede Berechtigung oben ist dafür da, dass eine Funktion arbeitet – und für
nichts sonst. Du musst das nicht glauben: Hop ist Open Source, den sammelnden
Code gibt es schlicht nicht – lies ihn in diesem Repository. Im Einstellungsfenster der
App gibt es den Bereich «App-Berechtigungen» mit derselben Liste und dem aktuellen
Stand jeder einzelnen.

Das Update auf 1.10.0 löscht alle Berechtigungen einmal und fragt sie neu ab.
Eine Berechtigung gehört zu einer Signatur, und Hops Signatur wechselte, als
Apple sie ausstellte: die der alten Signatur erteilten standen zwar in der
Liste, wirkten aber nicht mehr. Ab 1.10.0 überstehen sie ein Update.

Website: [hop.tools](https://hop.tools)

## Kostenlos – und warum

Hop ist völlig kostenlos: keine Testphase, keine Pro-Version, keine
In-App-Käufe. Keine Werbung, keine Datenerfassung, keine Konten – es gibt
nichts zu monetarisieren und nichts zu verkaufen. Es ist ein persönliches
Projekt: Ich habe Hop für mich selbst gebaut, nutze es täglich und teile es
einfach. Wenn es nützlich ist, gib es weiter. Und wenn du etwas beisteuern
möchtest, gibt es jetzt eine Möglichkeit, Hop zu unterstützen – einfach ein
Geschenk, ohne dass etwas dahinter verborgen ist.

## Aus dem Quellcode bauen

Swift Package Manager, macOS 14+, keine externen Abhängigkeiten:

```bash
git clone https://github.com/antonyshakirov/hop.git
cd hop
swift build
./scripts/build-app.sh
```

Dev-Workflow, Release-Pipeline und die Verhaltensspezifikation findest du in
[docs/development.md](../development.md) und [docs/spec.md](../spec.md).

## Unterstütze das Projekt

Drei Wege, jeder davon willkommen:

- **[Hop mit einem Beitrag unterstützen](https://web.tribute.tg/d/Nvk)** – er
  geht direkt in neue Funktionen und Fixes. Freiwillig, ohne Perks, ohne
  Bezahlschranke: jedes Modul ist für alle gleich.
- **[Dem Repo einen Stern geben](https://github.com/antonyshakirov/hop/stargazers)** –
  über Sterne finden andere es.
- **[Ein Issue eröffnen](https://github.com/antonyshakirov/hop/issues)** – ein
  Bug-Report oder eine Idee ist genauso wertvoll.

## Autor & Lizenz

Entwickelt von [Anton Shakirov](https://www.antonshakirov.com/en).
Veröffentlicht unter der [MIT-Lizenz](../../LICENSE): frei nutzen und
verändern, den Copyright-Hinweis behalten – die App als eigene Arbeit
auszugeben ist ein Lizenzverstoß.
