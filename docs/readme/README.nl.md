<div align="center">

<img src="../../assets/icon/hop-icon-app.svg" width="96" alt="Hop-appicoon – asterisk van vier lijnen">

# Hop

**2.6.3**

- Klembord: een uitgeklapte lijst kan altijd weer worden ingeklapt.
- Monitor: op Apple Silicon komt de processortemperatuur van de kernsensoren, net als in het koelvenster, en de grafische chip heeft een eigen meting.
- Monitor: de schijfregel kan vrije ruimte tonen in plaats van gebruikte.

**2.6.2**

- Installatieassistent: „Overslaan” leidt naar één overzichtsscherm met alles wat aan staat, en de nieuwe stap voor sneltoetsen heeft een hoofdschakelaar, zodat de paneeltoets uit kan.
- Instellingen → Automatisering verbindt een AI-agent (Claude Code, Codex, Cursor, VS Code en andere programma's): Hop toont de kant-en-klare opdracht of het configuratieblok, en de agent kan daarna timers zetten, taken toevoegen en de tracker aanzetten. Dit werkt via hopctl mcp, een MCP-server.
- Tracker: exporteer je geschiedenis als CSV of JSON.
- Instellingen en handboek hebben zoeken, en er is een opdrachtenpalet.
- Kleinigheden: namen op de plank passen onder hun pictogrammen en de agentbrug belast de processor minder.

**2.6.1**

- De klepmodus houdt de Mac wakker, ook als een andere app de sluimerstand weer toestaat.
- De monitor toont hoeveel CPU-kernen bezig zijn, bijvoorbeeld 8/10.
- Timer: voeg na afloop 5 minuten toe vanuit de melding. De tracker toont je reeks actieve dagen.
- Shift-klik opent een item van het klembord, de plank neemt bestanden en mappen op, en een verborgen module keert terug naar zijn oude plek. In schermafbeeldingen blijft de instellingenbalk voor de vervaging altijd op het scherm.

**2.6.0**

- Nieuwe module prompter: toont tekst om voor te lezen boven je scherm tijdens een stream of presentatie.
- Fouten met gesloten klep en koeling verholpen.
- Het verwijderen werkt voor apps uit de App Store: Hop vraagt om het beheerderswachtwoord in plaats van volledige schijftoegang.
- Andere kleine fouten verholpen.

**2.5.10**

- De klepmodus blijft aan als je de klep weer opent, hoe lang hij ook dicht was.

**2.5.9**

- De klepmodus blijft aan tot je hem uitzet, de tijd om is of de Mac slaapt of uitschakelt.
- Het menu om een torrent te verwijderen past op één regel. De koelmelding verschijnt alleen na een handmatige ventilatormodus.

**2.5.8**

- Opdrachten van AI-agents komen altijd bij Hop aan, ook als er een testversie van Hop naast staat.

**2.5.7**

- Met het deksel dicht en het scherm uit gaan Awake en de dekselschakelaar niet meer na ongeveer anderhalve minuut uit. Zet een beveiliging de dekselschakelaar uit, dan blijft Awake draaien.

**2.5.6**

- De audiomixer starten en Hop Mix stoppen houden Hop niet meer op. De mixer toont het starten vanaf de klik.

**2.5.5**

- Bediening reageert bij de klik: de knop voor gesloten deksel, koelmodi, VPN, het netwerkfilter, toetsenbordvergrendeling, starten bij inloggen en het stoppen van de snelheidstest. Een geweigerde wijziging springt terug met de reden.
- Apps verwijderen, de prullenmand legen, een update installeren en vensters schikken houden Hop niet meer op.

**2.5.3**

- Persoonlijke plugins: importeer je bestanden in de instellingen. Elke plugin begint uitgeschakeld en vraagt vóór uitvoering om toegang.
- Koelmodi worden bij selectie toegepast; de monitor toont de bevestigde modus. Macs zonder ventilatoren geven dat aan.
- De dekselschakelaar en Awake-timer werken onafhankelijk van elkaar.
- Beweeg over klemborditems om tekst of afbeeldingen te bekijken. De sneltoets is standaard uitgeschakeld.

[SDK](../plugins/sdk-v1.md) · [eigen plugin maken](../plugins/authoring.md)

**Een piepklein menubalk-hulpje voor macOS: timer, tijdregistratie,
takenlijst, slaapblokkering, systeemmonitor, klembordgeschiedenis,
bestandsconverter, vensterbeheer, een lichte torrentclient,
schermafbeeldingen, tekenen over het scherm, tekstherkenning en meer. Je zet aan
wat je nodig hebt en verdeelt het over tot vier tabbladen op het icoon.
Eén klik – en alles wat je nodig hebt staat meteen klaar.**

[![Latest release](https://img.shields.io/github/v/release/antonyshakirov/hop)](https://github.com/antonyshakirov/hop/releases/latest)
[![Downloads](https://img.shields.io/endpoint?url=https%3A%2F%2Fhop.tools%2Fapi%2Fhop%2Fdownloads&color=ffd60a)](https://hop.tools/api/hop/downloads)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../../LICENSE)
![Platform](https://img.shields.io/badge/macOS-14%2B-black)
[![Stars](https://img.shields.io/github/stars/antonyshakirov/hop?style=social)](https://github.com/antonyshakirov/hop/stargazers)

[Local verification](../local-verification/README.md)

<a href="https://trendshift.io/repositories/213776"><img src="https://trendshift.io/api/badge/trendshift/repositories/213776/daily?language=Swift" alt="Trendshift: Swift repository of the day" width="250" height="55"></a>

⭐ Hop heeft 225 sterren nodig om in de officiële Homebrew-catalogus te komen, en elke ster brengt dat dichterbij.

📣 Volg Hop op [Instagram](https://www.instagram.com/hop.tools/) en [X](https://x.com/hoptools).

[![Support the project](https://img.shields.io/badge/support%20the%20project-555?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0iI0ZGNDUzQSI%2BPHBhdGggZD0iTTEyIDIxLjM1bC0xLjQ1LTEuMzJDNS40IDE1LjM2IDIgMTIuMjggMiA4LjUgMiA1LjQyIDQuNDIgMyA3LjUgM2MxLjc0IDAgMy40MS44MSA0LjUgMi4wOUMxMy4wOSAzLjgxIDE0Ljc2IDMgMTYuNSAzIDE5LjU4IDMgMjIgNS40MiAyMiA4LjVjMCAzLjc4LTMuNCA2Ljg2LTguNTUgMTEuNTRMMTIgMjEuMzV6Ii8%2BPC9zdmc%2B)](https://web.tribute.tg/d/Nvk)

[Bahasa Indonesia](README.id.md) · [Deutsch](README.de.md) · [English](../../README.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · **Nederlands** · [Polski](README.pl.md) · [Português](README.pt.md) · [Türkçe](README.tr.md) · [Tiếng Việt](README.vi.md) · [Русский](README.ru.md) · [Српски](README.sr.md) · [עברית](README.he.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [ไทย](README.th.md) · [한국어](README.ko.md) · [中文](README.zh.md) · [日本語](README.ja.md)

<img src="https://hop.tools/screens/nl/overview.webp" width="360" alt="Hop-paneel – menubalktimer met dot-matrixdisplay, presets en werk-rustcycli">

</div>

Hop woont in de menubalk van je Mac en vervangt een handvol kleine
hulpprogramma's: een timer in Pomodoro-stijl, een tijdregistratie met
takenlijst, een slaapblokkering à la caffeinate, een systeemmonitor, een
klembordbeheerder, een drag-and-drop-bestandsconverter, een venster-snapper, een app-firewall en een lichte torrentclient – één lichtgewicht native app, met de modules
die je gebruikt verdeeld over tot vier tabbladen op het icoon.


## Downloaden

- **[Hop.dmg](https://github.com/antonyshakirov/hop/releases/latest/download/Hop.dmg)** – openen en `Hop.app` naar de map Apps slepen (aanbevolen)
- Homebrew: `brew install --cask antonyshakirov/tap/hop`
- `Hop-x.y.z.zip` – dezelfde app als een gewoon archief (gebruikt door de ingebouwde updater); zie de [nieuwste release](https://github.com/antonyshakirov/hop/releases/latest)
- Snelle mirror: [hop-dl.b-cdn.net/products/hop/Hop.dmg](https://hop-dl.b-cdn.net/products/hop/Hop.dmg)

Hop is ondertekend met een Apple Developer ID en genotariseerd door Apple,
dus macOS opent het als elke andere app. De broncode is openbaar en
ingebouwde updates worden geverifieerd met Ed25519. Vereist macOS 14 of
nieuwer.

### 2.4.6

### 2.4.5

- menubalk: kies schijfruimte, geheugen, batterij en andere waarden
- instellingen: modules zijn op functie gegroepeerd
- paneel: hoogte past bij elk tabblad

### 2.4.4

- Tijdregistratie: toetsenbordinvoer voor opgeslagen tijdsduren hersteld.
- Tijdvelden accepteren alleen cijfers en dubbele punten. Tekst en invulhint zijn gelijk uitgelijnd.

### 2.4.3

- Torrents: niet-geselecteerde bestanden worden niet meer aangemaakt of gewijzigd.
- Tijdregistratie: een gewijzigde sessieduur behoudt de exacte starttijd.

### 2.4.1

- Nogmaals klikken op het menubalkpictogram verbergt het paneel.
- Nummervelden bewaren de invoer bij het wisselen tussen instellingen.
- Bij één tabblad wordt de rij voor instellingen en afsluiten verborgen. Beide acties blijven in het rechtermuisknopmenu van het pictogram.

### 2.3.2

- Systeemmonitor: geheugen en grafische belasting laten het probleemteken in de menubalk oplichten, en grafische belasting heeft eigen drempels.
- Wakker blijven: de sessie en werken met gesloten klep komen terug na een update.

### 2.3.1

- Met twee beeldschermen blijft het paneel bij de menubalk wanneer de inhoud hoger is dan het scherm.

### 2.3.0

- Hop vindt en verwijdert de resten van apps die niet helemaal zijn verwijderd.
- macOS 27: betere compatibiliteit.
- Klembord: met rechtsklik kun je een item als bestand opslaan.
- Torrents: één bestand van een torrent verwijderen, en rechtsklik op een rij opent een menu.
- Verkeer blokkeren: een filterschakelaar in het venster.
- Overige bugfixes en verbeteringen.

### 2.2.1

- De module ‘verkeer blokkeren’ toont geen melding meer als het filter opnieuw start.

### 2.2.0

- Nieuwe module ‘verkeer blokkeren’: zie welke programma's online gaan en waarheen, en blokkeer met één klik een heel programma of maar één adres ervan.
- Hop is aangepast aan macOS 27.
- Tekstherkenning: de eerste lezing na een update gaat meteen, en een instelling bepaalt of het venster opent.
- De snelheidstest kan eerder worden gestopt.

### 2.1.8

- foutoplossingen

## Functies

### Ruimtes

Het icoon houdt tot vier tabbladen, en je sleept elke module naar het
tabblad dat je wilt: de timer op de een, de monitor op de ander, wat je
zelden opent aan de kant. De aan-uitknop naast een module schakelt hem
uit: hij houdt zijn plek, maar draait niet meer – geen sneltoets, geen teken,
niets dat op de achtergrond wordt verzameld.

### Timer & cycli

Een dot-matrix-countdown die je in één gebaar instelt: sleep de cijfers, tik
de tijd in zoals op een magnetron, of kies een preset. Werk-rustcycli (25/5
Pomodoro, 52/17, 90/15 – of je eigen), een stopwatch, een stash die een
lopende timer bewaart terwijl je een andere probeert, en een eindmelding die
desgewenst ook je media pauzeert. Als de countdown afloopt, klinkt er één
geluid en knipperen de cijfers tot je reset.

<div align="center">
<img src="https://hop.tools/screens/nl/timer.webp" width="420" alt="Hop – Timer & cycli">
</div>

→ [Pomodoro timer for Mac](https://hop.tools/features/pomodoro-timer/)

### Tijdregistratie & taken

Taken kunnen in projecten worden gegroepeerd, elk met een eigen som, en een
schakelaar boven de lijst toont vandaag, deze week of alles. Een lopende taak
telt de sessie waarin je zit, vanaf nul; het ✓ ernaast sluit die sessie en in
de rij staat weer de som van de periode. Open een taak en al haar stukken tijd
staan er: de duur of het moment wijzigen, een sessie toevoegen die niemand
startte, of er een verwijderen; handmatige correcties staan in dezelfde lijst,
zodat de regels optellen tot het totaal erboven. Loopt er een te lang, dan
herinnert een banner je na acht uur. Ernaast staat een aparte to-do-lijst,
waarin afgevinkte items naar onderen zakken.

Meerdere taken kunnen tegelijk lopen, en in de menubalk staat de klok die het
laatst is gestart.

Klik op een taak en de regel klapt open: de volledige tekst op de eerste regel,
daaronder een beschrijving, een ster voor favorieten. Een to-do kan ook een
herinnering dragen – dag, tijd en de weekdagen die je wilt herhalen – en Hop laat
het weten: een banner met «uitstellen» en «klaar», geluid, een teken in de
menubalk; elk apart aan te zetten.

**Ook je eigen AI-agent kan taken toevoegen.** De lijst is een gewoon
JSON-bestand en Hop pikt wijzigingen tijdens het draaien op, zodat een agent –
of een script, of jij in een teksteditor – een taak kan toevoegen en hem ziet
verschijnen. Hop voert ook
opdrachten uit een bestand uit en begrijpt `hop://`-links: diezelfde agent, of een
Opdracht rond zo'n link, kan een timer starten, een taak met herinnering
toevoegen of lezen wat er draait. Zie
[docs/automation.md](../automation.md).

<div align="center">
<img src="https://hop.tools/screens/nl/tracker.webp" width="420" alt="Hop – Tijdregistratie & taken">
</div>

→ [Time tracker for Mac](https://hop.tools/features/time-tracker/)

### Geen slaap

Houdt de Mac wakker van 15 minuten tot ∞. „scherm blijft aan” laat ook het scherm branden.

De dekselknop schakelt de gesloten-dekselmodus onafhankelijk van Awake. hij kiest geen ∞ en verandert de timer niet. amber betekent actief.

Met gesloten deksel stopt de modus na de systeemslaaptimer als geen app de Mac wakker houdt. macOS bepaalt daarna de slaap; de ventilatormodus blijft behouden.

De modus loopt via een achtergronddienst die één keer in Systeeminstellingen wordt toegestaan. de dienst herstelt zelf slaap en ventilatorbesturing: bij 10% batterij zonder netstroom, bij een hittemelding van macOS, direct nadat Hop stopt of crasht, en na 90 seconden als Hop niet meer reageert.

Updates wachten tot beide regelingen uit zijn. zet de Mac op een stevige, geventileerde ondergrond.

<div align="center">
<img src="https://hop.tools/screens/nl/awake.webp" width="420" alt="Hop – Geen slaap">
</div>

→ [Keep your Mac awake](https://hop.tools/features/keep-mac-awake/)

### Systeemmonitor

CPU- en GPU-belasting en -temperatuur, geheugen en swap, netwerk, schijf,
batterijconditie en stroomverbruik – livewaarden met sparkline-grafieken,
kleurdrempels die je zelf instelt, °C/°F en een uptime-regel. De metingen
komen rechtstreeks van macOS en worden alleen bijgewerkt zolang het tabblad
open is. De geheugenrij waarschuwt ook als veel geheugen naar de schijf is
verhuisd, en niet pas als macOS zelf krapte meldt.

<div align="center">
<img src="https://hop.tools/screens/nl/system.webp" width="420" alt="Hop – Systeemmonitor">
</div>

→ [System monitor for Mac](https://hop.tools/features/system-monitor/)

koeling: automatisch / maximaal / vast toerental / op temperatuur. Handmatige regeling is beschikbaar op compatibele Macs met ventilatoren.

Een door de beheerder goedgekeurde dienst regelt ventilatoren en beveiligt sessies met gesloten klep.

updates wachten tot beide regelingen uit zijn. zet de Mac op een stevige, geventileerde ondergrond.

### Klembordgeschiedenis

De laatste 100 (tot 300) dingen die je kopieerde – tekst, afbeeldingen en
bestanden – met één klik terug te kopiëren of direct te plakken in de vorige
app. Gekopieerde bestanden worden op naam onthouden (meerdere tegelijk
verschijnen als «naam +N»), en bij het plakken komt het bestand zelf terug.
Wachtwoorden en andere verborgen invoer worden nooit opgeslagen.

De sneltoets voor de geschiedenis staat standaard uit. Stel hem in bij instellingen → sneltoetsen. ⌘1–⌘9 kopieert een resultaat; pijltjes en enter selecteren en kopiëren. Escape sluit het venster.

<div align="center">
<img src="https://hop.tools/screens/nl/clipboard.webp" width="420" alt="Hop – Klembordgeschiedenis">
</div>

→ [Clipboard history for Mac](https://hop.tools/features/clipboard-history/)

### Bestandsconverter

Sleep een lading afbeeldingen, pdf's, video's of audio op het paneel: JPEG,
PNG, HEIC, AVIF en WebP als uitvoer; pdf-compressie; HEVC-videoverkleinen met
een eerlijke live-schatting van de bestandsgrootte vóór je converteert. Alles
wordt lokaal verwerkt. Video kan bij het converteren ook opnieuw worden
gekaderd – 9:16, 4:5, vierkant of 16:9, bijgesneden, met balken of op een
vervaagde kopie – en de compressie heeft een eigen niveau, zodat de vooraf
beloofde grootte de werkelijke is.

Eén knop zet een clip klaar voor waar hij heen gaat – reels, feed, tiktok,
shorts of youtube – en schrijft kader, resolutie en compressie zoals het
platform zelf aanraadt, met de resulterende bitrate naast de schuif. MKV en
WebM worden eerst omgepakt naar MP4 (macOS opent geen van beide) door een
klein hulpje dat één keer downloadt. Pages-, Numbers- en Keynote-documenten
worden in batches geëxporteerd door de apps zelf: naar PDF, of naar docx, xlsx
en pptx.

Webpagina's zijn er ook bij: plak een adres of laat een opgeslagen pagina
vallen, en er komt PDF, docx, Markdown, RTF of platte tekst uit.

<div align="center">
<img src="https://hop.tools/screens/nl/converter.webp" width="480" alt="Hop – Bestandsconverter">
</div>

→ [File converter for Mac](https://hop.tools/features/file-converter/)

### Vensterbeheer

Klik vensters vast op helften, kwarten, derden en het midden via een
zonesymbool of een ⌃⌥-sneltoets – geen extra app nodig.

<div align="center">
<img src="https://hop.tools/screens/nl/windows.webp" width="420" alt="Hop – Vensterbeheer">
</div>

→ [Window manager for Mac](https://hop.tools/features/window-manager/)

### Torrents

Een lichte BitTorrent-client in hetzelfde paneel: sleep een .torrent-bestand
erin of plak een magnet-link, kies precies welke bestanden je downloadt –
vooraf of zelfs tijdens de download –, pauzeer, hervat en seed, met een
optionele stop bij ratio 1.0. De module staat standaard uit; bij het
inschakelen wordt de opensource-engine opgehaald als een kleine aparte
download (~26 MB, met geverifieerde handtekening) die alleen via een lokale
poort met Hop praat. Hop kan ook de standaardapp worden voor
.torrent-bestanden en magnet-links.

<div align="center">
<img src="https://hop.tools/screens/nl/torrents.webp" width="420" alt="Hop-torrents – lichte BitTorrent-client in het menubalkpaneel">
</div>

→ [Lightweight torrent client for Mac](https://hop.tools/features/torrent-client/)

### Bestandsarchieven

De regel van de module opent een venster, en dáárin sleep je je bestanden – ⌘V
kan ook, meerdere bestanden tegelijk. Wat je toevoegt wacht in een lijst tot je
op de knop drukt: archieven worden uitgepakt, al het andere gaat in één archief.
Het resultaat komt standaard op het bureaublad, of naast het origineel, of in
een map naar keuze. Ondersteund zijn zip, rar, 7z, tar, tar.gz, tar.bz2, tar.xz
en gz; voor rar en 7z wordt de eerste keer een kleine, op handtekening
gecontroleerde helper (~6 MB) opgehaald. Hop pakt rar uit maar maakt het nooit –
het formaat is propriëtair. «Hop als standaard voor archieven» bij de instellingen biedt
alleen rar aan wanneer geen Apple-app het beheert, en kan rar terugpakken van
apps van derden; zip, 7z en de native formaten blijven bij Archiefhulpprogramma. Het
werkt ook met een verborgen module, en de kaart toont de echte stand, zodat hij nooit een standaard claimt die Finder al aan een andere app heeft gegeven. Dubbelklikken op een archief in Finder pakt het uit vlak naast het bestand, in een eigen klein voortgangsvenster, en een mislukte poging laat niets verborgens achter. Bestanden die Hop opent dragen een eigen pictogram met het formaat erop, zodat een map in één oogopslag leesbaar is.

<div align="center">
<img src="https://hop.tools/screens/nl/archives.webp" width="480" alt="Hop – Bestandsarchieven">
</div>

→ [Unzip rar, 7z and zip on your Mac](https://hop.tools/features/archive-manager/)

### Documenten

De converter kan nu documenten: markdown → PDF, opgemaakt door Hop zelf,
Word-bestanden (.docx, .doc, .rtf) → PDF of markdown, en de tekst uit een PDF als
markdown – een gescande pagina wordt gelezen door Vision van Apple. Native en
offline, zonder meegeleverd officepakket en zonder downloads.

→ [Document conversion on Mac](https://hop.tools/features/file-converter/)

### Kleurenpipet

Pak met de systeemloep elke kleur van je scherm: hij blijft in een lijst staan,
elke rij met hex, rgb en hsl in een eigen kolom – klik er een en precies die
notatie wordt gekopieerd. De volgorde verandert nooit onder je cursor, hoeveel
kleuren je bewaart en hoeveel rijen je ziet zijn instellingen, en toestemming
voor schermopname is niet nodig: de loep geeft één kleur terug en verder niets.

<div align="center">
<img src="https://hop.tools/screens/nl/colors.webp" width="420" alt="Hop – Kleurenpipet">
</div>

→ [Color picker for Mac](https://hop.tools/features/color-picker/)

### Tekstherkenning

Kader een deel van je scherm, of sleep een afbeelding in het venster en plak er
een met ⌘V: de tekst en eventuele QR-codes komen in een venster dat je kunt
lezen, bijwerken en waaruit je kunt kopiëren, en gaan tegelijk naar de
klembordgeschiedenis. Regeleindes blijven staan, dus een tabel of een stukje code
blijft leesbaar.
De herkenning is Vision van Apple, volledig op deze Mac.

Staat er een webadres in het resultaat, dan verschijnt de knop «link openen»:
de link uit een QR-code op een rekening opent meteen in de browser, zonder dat
je je telefoon pakt. Alleen webadressen: een gescande code is invoer van
buiten, dus een telefoonnummer, een wifiwachtwoord of een visitekaartje blijft
gewone tekst.

<div align="center">
<img src="https://hop.tools/screens/nl/recognition.webp" width="480" alt="Hop – Tekstherkenning">
</div>

→ [Text recognition for Mac](https://hop.tools/features/text-recognition/)

→ [Scan a QR code on your Mac](https://hop.tools/features/scan-qr-code-on-mac/)

### Schermafbeeldingen

Kader een gebied in, neem het venster onder de aanwijzer of het hele scherm: de editor opent met de afbeelding er al in. Markeer met potlood, marker, pijlen, vormen, genummerde stappen en tekst, verberg wat privé is achter vervaging of een mozaïek, of vervaag alles BEHALVE waar je naar wijst. Bewaar daarna het bestand of kopieer het naar het klembord.

Hetzelfde gebied neem je met één toets opnieuw, precies wat een reeks van hetzelfde scherm nodig heeft. Een opname kan voor een pagina worden aangekleed: achtergrond, lucht eromheen, ronde hoeken, schaduw, browserkader en je eigen watermerk, in tekst of als afbeelding.

<div align="center">
<img src="https://hop.tools/screens/nl/shot.webp" width="480" alt="Hop – Editor voor schermafbeeldingen">
</div>

→ [Screenshots on Mac](https://hop.tools/features/screenshots/)

### Over het scherm tekenen

Teken tijdens een gesprek, een opname of een review rechtstreeks op het scherm: potlood, brede marker die de tekst eronder leesbaar laat, pijlen, vormen en genummerde stappen. Vervagende inkt verdwijnt vanzelf een paar seconden nadat je de aanwijzer optilt, dus midden in een zin hoef je niets op te ruimen. De loep en de vervaging werken ook op het levende scherm: vergroot een detail zodat iedereen in het gesprek het ziet, of dek een naam af die er niet had mogen staan.

Eén schakelaar geeft de kliks terug aan de apps eronder terwijl de markeringen op het scherm blijven, zodat je gewoon doorwerkt met je aantekeningen voor je neus. «Bewaren» en «kopiëren» leggen het scherm samen met de tekening vast. Anderen zien de markeringen als je het hele scherm deelt; één gedeeld venster stelt macOS helemaal zelf samen, en daar kan geen enkele laag bij.

<div align="center">
<img src="https://hop.tools/screens/nl/annotate.webp" width="480" alt="Hop – Over het scherm tekenen">
</div>

→ [Draw on your screen](https://hop.tools/features/draw-on-screen/)

### Toetsenbordslot

Tik 1, 5 of 15 minuten – of ∞ – en het hele toetsenbord reageert niet meer, zodat
je het kunt afnemen zonder de Mac uit te zetten of de klep te sluiten. Een
schermvullende afdekking legt uit wat er gebeurt en het menubalkpictogram wordt
een toetsenbord. Vier uitwegen: de knop op de afdekking, de knop in het paneel,
het paneel openen, of esc + shift vijf seconden vasthouden. Een korte druk op de
aan/uit-toets wordt ook geslikt; hem ingedrukt houden zet de Mac nog steeds uit,
want dat regelt de hardware.

<div align="center">
<img src="https://hop.tools/screens/nl/keyboard.webp" width="480" alt="Hop – Toetsenbordslot">
</div>

→ [Lock your Mac keyboard](https://hop.tools/features/keyboard-lock/)

### Snelheidstest

Eén tik meet de verbinding met macOS' eigen networkQuality tegen Apples servers – down, up en reactiesnelheid, en het laatste resultaat blijft in de rij staan.

<div align="center">
<img src="https://hop.tools/screens/nl/speed.webp" width="420" alt="Hop – Snelheidstest">
</div>

→ [Internet speed test for Mac](https://hop.tools/features/internet-speed-test/)

### Het icoon in de menubalk

Op het icoon zitten kleine markeringen: de lopende tijd, de slaapblokkade, een
herinnering die afging, een stip zolang er een vpn staat (oranje als er niets meer
doorheen gaat) en pijlen zolang torrents lopen – in kleur of monochroom, elk apart uit
te zetten. Hops eigen vensters verschijnen in het Dock zolang ze open zijn, dus één
klik haalt er een terug in plaats van het paneel te openen, en het icoon vertrekt met
het laatste venster.

### Thema's, sneltoetsen en veilige modus

Donker en licht thema met filmkorrel-textuur, globale sneltoetsen, starten bij inloggen en een veilige modus die de app uit een crashlus haalt – alles in één instellingenvenster.

<div align="center">
<img src="https://hop.tools/screens/nl/settings.webp" width="480" alt="Hop – Instellingen">
</div>

### VPN

Elke VPN die je Mac kent, elk met een eigen schakelaar, van welke aanbieder ook.
Hop leest de lijst rechtstreeks uit systeeminstellingen: een client die je gisteren
installeerde verschijnt vanzelf, een verwijderde verdwijnt. Hier valt niets toe te
voegen of in te stellen, en je hoeft niet te wachten tot iemand jouw aanbieder
ondersteunt.

Verbind en verbreek zonder iets te openen. Zolang een tunnel staat, brandt een klein
puntje in de hoek van het menubalkicoon, naast de andere indicatoren, zodat je het
ook met gesloten paneel ziet: groen zolang er iets doorheen gaat, oranje wanneer de
tunnel aanstaat maar er niets terugkomt. Een stilletjes gestorven verbinding ziet er
zo niet langer gezond uit, en het paneel wijst de rij aan. Klik op de naam en het
venster van die VPN gaat open voor de keren dat je het nodig hebt – om een land te
kiezen of een instelling te wijzigen – en zodra je het sluit, sluit Hop de app weer.
Zo blijft die niet in het Dock en de menubalk hangen voor een schakelaar die je twee
keer per week aanraakt. De verbinding blijft: de tunnel wordt door het systeem
vastgehouden, niet door de app.

De regel toont wat de client zelf meldt: zijn naam en tussen haakjes wat de
configuratie toevoegt, meestal het land. Hop raadt het land nooit uit het
serveradres: het register zegt waar een reeks geregistreerd staat, niet waar de
machine staat, en een verkeerd land dat stellig wordt gemeld is erger dan geen.

De stip kun je in de instellingen uitzetten – de module en de schakelaars werken gewoon door.

<div align="center">
<img src="https://hop.tools/screens/nl/vpn.webp" width="420" alt="Hop – VPN-schakelaars">
</div>

→ [VPN switcher for Mac](https://hop.tools/features/vpn-switcher/)

### Verkeer blokkeren

Zie welke programma's op je Mac online gaan, en waarheen – en blokkeer elk daarvan. Elk programma dat verbinding maakt, verschijnt met de adressen die het bereikte. Een klik op het label sluit het hele programma af van het netwerk; open het, en één adres kan apart geblokkeerd worden – een licentiecontrole bijvoorbeeld, terwijl de rest van het verkeer doorgaat. Een regel kan al worden ingesteld voordat een programma ooit verbinding maakt: elke geïnstalleerde app staat in de lijst, en een lijst met adressen geladen uit een bestand (één per regel, of een hosts-bestand) wordt voor alle programma's tegelijk geblokkeerd. De rij in het paneel telt de blokkades; het venster erachter bevat de rest, en een rij blijft op zijn plek als je hem wijzigt.

Hop doet dit met het netwerkfilter dat macOS precies hiervoor biedt, hetzelfde soort dat LuLu en Little Snitch gebruiken. De eerste keer vraagt macOS je dit toe te staan in systeeminstellingen. Het filter beslist bij het eerste pakket van een verbinding en kijkt er nooit in: het blokkeert een hele server, nooit één pagina erop, en Hop ontsleutelt niets. Stopt het filter ooit, dan blijft internet werken – er wordt niets geblokkeerd tot het terug is –, en de module uitzetten stopt jouw blokkades, niet het internet.

De module staat standaard aan en blijft stil: zonder regels gaat alles door. Vragen bij nieuwe verbindingen is een instelling – aangezet vraagt een kaart rechtsboven naar een verbinding die geen regel dekt, voor dat adres of het hele programma.

<div align="center">
<img src="https://hop.tools/screens/nl/network.webp" width="560" alt="Hop – verkeer blokkeren: programma's, hun adressen, toegestaan en geblokkeerd">
</div>

→ [App firewall for Mac](https://hop.tools/features/app-firewall/)

### Apps

Een raster met de programma's die je de hele dag opent – één klik weg, zonder
omweg via de map Programma's. Druk op + en kies ze, of sleep ze uit de Finder;
er passen er negen naast elkaar, tot acht rijen.

Sleep een symbool om het te verplaatsen: een gele lijn laat zien tussen welke
twee symbolen het landt en de rest schuift opzij, net als op een beginscherm. De
bewerkknop start het wiegen, elk symbool krijgt een ✕ en het raster kan een
eigen naam krijgen; daar zet je ook de namen onder de symbolen uit, als je je
apps op het oog herkent. Houd zoveel rasters aan als je wilt – werk op het ene
vlak, de rest op het andere – elk met eigen apps.

Rasters ontstaan en verdwijnen waar je de modules ordent: in de instellingen of
in de moduletabel zelf, waar de ✕ op de chip van een raster het definitief
verwijdert. Een nieuw raster begint leeg en zegt dat ook, tot je het vult.

<div align="center">
<img src="https://hop.tools/screens/nl/apps.webp" width="420" alt="Hop – App-raster">
</div>

→ [App launcher for Mac](https://hop.tools/features/app-launcher/)

### Apps verwijderen

Sleep een app op de rij, of kies hem uit de lijst van alles wat geïnstalleerd is, en hij gaat mét wat hij op een stuk of dertig plekken achterliet: application support, caches, voorkeuren, containers, launch agents, plug-ins, installatiebonnetjes en de rest. Elke app in de lijst toont hoeveel hij weegt, de app en zijn gegevens apart. Een app die al in de prullenmand ligt wordt ook herkend: de identifier komt uit het pakket dat daar staat, of wordt afgeleid uit de resten die hem noemen.

Er wordt niets gewist. Alles gaat naar de prullenmand, dus een vergissing kost een herstel en geen bestand; en wat macOS niet afgeeft wordt met reden genoemd in plaats van stilletjes overgeslagen.

<div align="center">
<img src="https://hop.tools/screens/nl/uninstall.webp" width="480" alt="Hop – Een app verwijderen met alles wat hij achterliet">
</div>

Dezelfde module ruimt op zonder iets te verwijderen: elke app die een cache aanhoudt, de grootste eerst; installers in Downloads, op het bureaublad en in Documenten; gegevens van apps die je jaren geleden weghaalde; en de prullenmand met zijn omvang. Eén vinkje neemt een hele sectie. Wat het bewust laat liggen staat er ook bij – een container waarin cache en gegevens in één map zitten, de twintig gigabyte van een berichtenapp bijvoorbeeld: alleen die app weet welke helft weg kan.

<div align="center">
<img src="https://hop.tools/screens/nl/clean.webp" width="480" alt="Hop – Caches, installers, resten en de prullenmand opruimen">
</div>

→ [Uninstall apps on your Mac](https://hop.tools/features/app-uninstaller/)

### Geluid

Geluidsapparaten kiezen en hun volume regelen. Alleen deze microfoon wordt gedempt; apps met een andere microfoon blijven werken

Neemt tot 10 seconden op. Stop en luister. De opname blijft in het geheugen tot dit venster sluit. Systeemstandaard volgt de apparaten die in macOS zijn gekozen.

Start de mixer om elke app apart te regelen. elke invoer heeft versterking tot 200%, ruisonderdrukking en bas. kies Hop Input in je app voor de bewerkte mix. de mixer blijft actief na het sluiten van het venster; stop om de invoer vrij te geven.

## Talen

Bahasa Indonesia, Deutsch, English, Español, Français, Italiano, Nederlands, Polski, Português, Türkçe, Tiếng Việt, Русский, Српски, עברית, العربية, فارسی, اردو, हिन्दी, ไทย, 한국어, 中文, 日本語 – de app volgt standaard je systeemtaal.

## Steun het project

Hop is gratis en blijft dat. Als het een plek in je menubalk verdient, helpt een
vrijwillige bijdrage om nieuwe functies uit te brengen en de bestaande bij te
schaven – hij betaalt de tijd, niets anders.

**[→ Hop steunen](https://web.tribute.tg/d/Nvk)**

## Privacy – en waarom je de toestemmingen gerust kunt geven

**Hop verzamelt niets. Nu niet en later niet.** Geen eigen server, geen
analytics, geen telemetrie, geen accounts, geen crashrapporten. Elke toestemming
hieronder vraagt macOS pas wanneer je de functie die hem nodig heeft echt
gebruikt, en hij bestaat precies zodat die functie werkt – er wordt onderweg
niets verzameld. Je hoeft dat niet te geloven: de app is open source, en de code
die zou moeten verzamelen bestaat er simpelweg niet. Zoek in deze repository
naar een tracking-SDK of een analytics-aanroep – je vindt er geen.

Alles draait lokaal: geen server, geen analytics, geen accounts. De app
gebruikt het netwerk alleen om op updates te controleren, wanneer je de
ingebouwde snelheidstest draait en – als je de torrentmodule inschakelt – om
de engine eenmalig op te halen en het torrentverkeer zelf te verplaatsen. Die
updatecontrole stuurt de versie die je draait, en niets wat jou of je Mac
identificeert. Updates en de torrent-engine worden geleverd als ondertekende
archieven en vóór installatie geverifieerd met een Ed25519-handtekening.

De `downloads`-badge bovenaan telt elke download van elk releasebestand bij
elkaar op — de schijfkopieën voor Apple Silicon en Intel samen met de
zip-builds. Elke download telt, dus een Mac waarop iemand vijf versies met de
hand heeft opgehaald staat voor vijf: de app kwam daar vijf keer aan.
Automatische updates zitten er niet in, want de updater haalt die van hop.tools
en raakt de releasebestanden nooit aan; de handtekeningbestanden die met een
zip meekomen evenmin. Het tellen doet GitHub zelf, per bestand, dus voor dit
getal wordt niets over jou gemeten: de app stuurt geen enkele identificatie en
geen logboek van deze site komt erin terecht.

## Toestemmingen

Hop vraagt pas om een toestemming wanneer de functie die haar nodig heeft echt
gebruikt wordt; het instellingenvenster van de app somt ze allemaal op met hun stand:

- **microfoon** – sta microfoontoegang toe in macOS-instellingen om het niveau te testen

- **netwerk – hop.tools** – controleren op updates en ze downloaden, plus
  de twee optionele hulpjes (de torrent-engine en de 7-Zip-archiveerder)
- **netwerk – torrents, snelheidstest** – verkeer met andere peers zolang de
  torrentmodule aanstaat; de test gebruikt macOS' eigen networkQuality tegen de
  servers van Apple
- **toegankelijkheid** – plakken in de app eronder, de vensterbeheerder en de
  toetsenbordvergrendeling
- **schermopname** – de tekstherkenning bij het kaderen van een gebied,
  schermafbeeldingen, en de loep en de vervaging op de tekenlaag; de
  kleurenpipet heeft het niet nodig
- **berichtgeving** – het signaal van de timer en een afgeronde torrent
- **netwerkfilter** – één keer, voor verkeer blokkeren: macOS vraagt je het filter van Hop toe te staan in systeeminstellingen; wat het ziet blijft op deze Mac
- **beheerderswachtwoord** – één keer, voor de stand met gesloten klep (pmset
  draait alleen als root)
- **openen bij inloggen** – uit tot je het zelf aanzet

Niets wordt gevraagd voor een module die je niet hebt aangezet. Het enige verzoek dat bij het starten kan komen is het netwerkfilter, één keer, na de update die verkeer blokkeren brengt: die module staat standaard aan. Geen analytics, geen telemetrie, geen account, geen
crashrapporten: hop.tools wordt alleen benaderd om te vragen of er een
nieuwere versie is – en om die, of een van de twee optionele helpers, te
downloaden als jij ja zegt. Al het andere blijft op deze Mac: de
klembordgeschiedenis, bijgehouden tijd, de takenlijst, herkende tekst en kleuren.

Elke toestemming hierboven is er zodat een functie kan werken – en nergens
anders voor. Je hoeft dat niet te geloven: Hop is open source, en de code die
zou moeten verzamelen bestaat er simpelweg niet – lees hem in deze repository.
Het instellingenvenster van de app heeft een pagina «app-toestemmingen» met dezelfde lijst
en de huidige stand van elke toestemming.

Bijwerken naar 1.10.0 wist alle toestemmingen één keer en vraagt ze opnieuw.
Een toestemming hoort bij een handtekening, en die van Hop veranderde toen
Apple hem ondertekende: wat aan de oude handtekening was gegeven stond nog in
de lijst maar werkte niet meer. Vanaf 1.10.0 overleven ze een update.

Website: [hop.tools](https://hop.tools)

## Gratis, en waarom

Hop is volledig gratis: geen proefperiode, geen pro-versie, geen
in-app-aankopen. Geen advertenties, geen dataverzameling, geen accounts – er
valt niets te verdienen en niets te verkopen. Het is een persoonlijk project:
ik heb Hop voor mezelf gemaakt, gebruik het elke dag en deel het gewoon. Is het
nuttig, geef het dan door. En wil je bijdragen, dan is er nu een manier om Hop
te steunen – puur een cadeau, zonder dat er iets achter zit.

## Bouwen vanaf de broncode

Swift Package Manager, macOS 14+, geen externe afhankelijkheden:

```bash
git clone https://github.com/antonyshakirov/hop.git
cd hop
swift build
./scripts/build-app.sh
```

De dev-workflow, de release-pipeline en de gedragsspecificatie staan in
[docs/development.md](../development.md) en [docs/spec.md](../spec.md).

## Steun het project

Drie manieren, alle drie welkom:

- **[Hop steunen met een bijdrage](https://web.tribute.tg/d/Nvk)** – die gaat recht
  naar nieuwe functies en fixes. Vrijwillig, zonder perks, niets achter een
  betaalmuur: elke module is voor iedereen hetzelfde.
- **[Geef de repo een ster](https://github.com/antonyshakirov/hop/stargazers)** –
  via sterren vinden anderen het.
- **[Open een issue](https://github.com/antonyshakirov/hop/issues)** – een
  bugmelding of een idee is net zoveel waard.

## Auteur & licentie

Gemaakt door [Anton Shakirov](https://www.antonshakirov.com/en). Uitgebracht
onder de [MIT-licentie](../../LICENSE): vrij te gebruiken en aan te passen,
behoud de copyrightvermelding – de app als je eigen werk presenteren is een
schending van de licentie.
