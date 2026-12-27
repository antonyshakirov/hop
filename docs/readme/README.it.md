<div align="center">

<img src="../../assets/icon/hop-icon-app.svg" width="96" alt="Icona dell'app Hop – asterisco a quattro linee">

# Hop

**2.6.3**

- Appunti: un elenco espanso si può sempre comprimere di nuovo.
- Monitor: su Apple Silicon la temperatura del processore arriva dai sensori dei core, come nella finestra di raffreddamento, e la grafica ha una lettura propria.
- Monitor: la riga del disco può mostrare lo spazio libero invece di quello usato.

**2.6.2**

- Procedura di primo avvio: «Salta» porta a una schermata di riepilogo con tutto ciò che è attivo, e il nuovo passaggio delle scorciatoie ha un interruttore generale, così il tasto del pannello si può disattivare.
- Impostazioni → Automazione collega un agente IA (Claude Code, Codex, Cursor, VS Code e altri programmi): Hop mostra il comando o il blocco di configurazione pronto, poi l'agente può impostare timer, aggiungere attività e attivare il tracker. Funziona con hopctl mcp, un server MCP.
- Tracker: esporta la cronologia in CSV o JSON.
- Impostazioni e guida hanno la ricerca, e c'è una tavolozza dei comandi.
- Dettagli: i nomi sullo scaffale stanno sotto le icone e il ponte degli agenti usa meno CPU.

**2.6.1**

- La modalità coperchio tiene il Mac sveglio anche se un'altra app riattiva lo stop.
- Il monitor mostra quanti core della CPU sono occupati, per esempio 8/10.
- Timer: alla fine, aggiungi 5 minuti dalla notifica. Il tracker mostra la tua serie di giorni attivi.
- Maiusc-clic apre una voce degli appunti, lo scaffale accetta file e cartelle e un modulo nascosto torna al suo posto. Negli screenshot, la barra delle impostazioni della sfocatura resta sempre sullo schermo.

**2.6.0**

- Nuovo modulo teleprompter: mostra un testo da leggere sopra lo schermo durante una diretta o una presentazione.
- Errori corretti del coperchio chiuso e del raffreddamento.
- Il programma di disinstallazione rimuove le app dell’App Store: chiede la password di amministratore invece dell’accesso completo al disco.
- Altri piccoli errori corretti.

**2.5.10**

- La modalità coperchio resta attiva quando riapri il coperchio, per quanto a lungo sia rimasto chiuso.

**2.5.9**

- La modalità coperchio resta attiva finché non la spegni, scade il suo tempo o il Mac va in stop o si spegne.
- Il menu per rimuovere un torrent sta su una riga. L'avviso di raffreddamento compare solo dopo una modalità manuale delle ventole.

**2.5.8**

- I comandi degli agenti IA arrivano sempre a Hop, anche se accanto è installata una versione di prova di Hop.

**2.5.7**

- Con il coperchio chiuso e lo schermo spento, Awake e il pulsante del coperchio non si spengono più dopo circa un minuto e mezzo. Se una protezione spegne il pulsante del coperchio, Awake continua a funzionare.

**2.5.6**

- Avviare il mixer audio e fermare Hop Mix non bloccano più Hop. Il mixer mostra l’avvio dal clic.

**2.5.5**

- I comandi rispondono al clic: pulsante del coperchio chiuso, modalità di raffreddamento, VPN, filtro di rete, blocco della tastiera, avvio all’accesso e arresto del test di velocità. Una modifica rifiutata torna indietro con il motivo.
- Rimuovere app, svuotare il cestino, installare un aggiornamento e disporre le finestre non bloccano più Hop.

**2.5.3**

- Plugin personali: importa i tuoi file nelle impostazioni. Ogni plugin parte disattivato e chiede l’accesso prima di eseguire.
- Le modalità di raffreddamento si applicano alla selezione; il monitor mostra quella confermata. I Mac senza ventole lo indicano.
- Il pulsante del coperchio e il timer Awake funzionano in modo indipendente.
- Passa sulle voci degli appunti per vedere testo o immagini. La scorciatoia è disattivata per impostazione predefinita.

[SDK](../plugins/sdk-v1.md) · [crea il tuo plugin](../plugins/authoring.md)

**Un piccolo compagno per la barra dei menu di macOS: timer, monitoraggio
del tempo, cose da fare, anti-stop, monitor di sistema, cronologia degli
appunti, convertitore di file, gestore delle finestre, un client torrent
leggero, schermate, disegno sullo schermo, riconoscimento del testo e altro
ancora. Attivi quelli che ti servono e li distribuisci su fino a quattro
schede dell'icona. Un clic – e tutto ciò che ti serve è lì.**

[![Latest release](https://img.shields.io/github/v/release/antonyshakirov/hop)](https://github.com/antonyshakirov/hop/releases/latest)
[![Downloads](https://img.shields.io/endpoint?url=https%3A%2F%2Fhop.tools%2Fapi%2Fhop%2Fdownloads&color=ffd60a)](https://hop.tools/api/hop/downloads)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../../LICENSE)
![Platform](https://img.shields.io/badge/macOS-14%2B-black)
[![Stars](https://img.shields.io/github/stars/antonyshakirov/hop?style=social)](https://github.com/antonyshakirov/hop/stargazers)

[Local verification](../local-verification/README.md)

<a href="https://trendshift.io/repositories/213776"><img src="https://trendshift.io/api/badge/trendshift/repositories/213776/daily?language=Swift" alt="Trendshift: Swift repository of the day" width="250" height="55"></a>

⭐ A Hop servono 225 stelle per entrare nel catalogo ufficiale di Homebrew, e ogni stella lo avvicina all'obiettivo.

📣 Segui Hop su [Instagram](https://www.instagram.com/hop.tools/) e [X](https://x.com/hoptools).

[![Support the project](https://img.shields.io/badge/support%20the%20project-555?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0iI0ZGNDUzQSI%2BPHBhdGggZD0iTTEyIDIxLjM1bC0xLjQ1LTEuMzJDNS40IDE1LjM2IDIgMTIuMjggMiA4LjUgMiA1LjQyIDQuNDIgMyA3LjUgM2MxLjc0IDAgMy40MS44MSA0LjUgMi4wOUMxMy4wOSAzLjgxIDE0Ljc2IDMgMTYuNSAzIDE5LjU4IDMgMjIgNS40MiAyMiA4LjVjMCAzLjc4LTMuNCA2Ljg2LTguNTUgMTEuNTRMMTIgMjEuMzV6Ii8%2BPC9zdmc%2B)](https://web.tribute.tg/d/Nvk)

[Bahasa Indonesia](README.id.md) · [Deutsch](README.de.md) · [English](../../README.md) · [Español](README.es.md) · [Français](README.fr.md) · **Italiano** · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Türkçe](README.tr.md) · [Tiếng Việt](README.vi.md) · [Русский](README.ru.md) · [Српски](README.sr.md) · [עברית](README.he.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [ไทย](README.th.md) · [한국어](README.ko.md) · [中文](README.zh.md) · [日本語](README.ja.md)

<img src="https://hop.tools/screens/it/overview.webp" width="360" alt="Pannello di Hop – timer nella barra dei menu con display a matrice di punti, preset e cicli lavoro-pausa">

</div>

Hop vive nella barra dei menu del tuo Mac e sostituisce una manciata di
piccole utility: un timer in stile Pomodoro, un monitoraggio del tempo con
lista di cose da fare, un blocca-riposo in stile caffeinate, un monitor di
sistema, un gestore degli appunti, un convertitore di file drag-and-drop, uno strumento per agganciare le finestre, un firewall per le app e un client torrent leggero – una sola
app nativa e leggera, con i moduli che usi distribuiti su fino a quattro
schede dell'icona.


## Download

- **[Hop.dmg](https://github.com/antonyshakirov/hop/releases/latest/download/Hop.dmg)** – aprilo e trascina `Hop.app` in Applicazioni (consigliato)
- Homebrew: `brew install --cask antonyshakirov/tap/hop`
- `Hop-x.y.z.zip` – la stessa app come semplice archivio (usato dall'aggiornatore integrato); vedi l'[ultima release](https://github.com/antonyshakirov/hop/releases/latest)
- Mirror veloce: [hop-dl.b-cdn.net/products/hop/Hop.dmg](https://hop-dl.b-cdn.net/products/hop/Hop.dmg)

Hop è firmata con un Apple Developer ID e notarizzata da Apple, quindi macOS
la apre come qualsiasi altra app. Il codice sorgente è pubblico e gli
aggiornamenti integrati sono verificati con Ed25519. Richiede macOS 14 o
successivo.

### 2.4.6

### 2.4.5

- barra dei menu: scegli spazio su disco, memoria, batteria e altri dati
- impostazioni: moduli raggruppati per funzione
- pannello: altezza adattata a ogni scheda

### 2.4.4

- Tracciamento del tempo: corretta la modifica da tastiera delle durate registrate.
- I campi del tempo accettano solo cifre e due punti. Testo e suggerimento hanno lo stesso allineamento.

### 2.4.3

- Torrent: i file non selezionati non vengono più creati o modificati.
- Tracciamento del tempo: cambiare la durata conserva l’ora esatta di inizio.

### 2.4.1

- Un altro clic sull’icona nella barra dei menu nasconde il pannello.
- I campi numerici mantengono le modifiche passando a un’altra impostazione.
- Con una sola scheda, la riga delle impostazioni e di uscita è nascosta. Entrambe le azioni restano nel menu del clic destro sull’icona.

### 2.3.2

- Monitor di sistema: la memoria e il carico grafico accendono l'avviso problemi nella barra, e il carico grafico ha soglie proprie.
- Sveglio: la sessione e la modalità con coperchio chiuso tornano dopo un aggiornamento.

### 2.3.1

- Con due schermi, il pannello resta sotto la barra dei menu quando il contenuto è più alto dello schermo.

### 2.3.0

- Hop trova e rimuove i resti delle app che non sono state eliminate del tutto.
- macOS 27: compatibilità migliorata.
- Appunti: con il clic destro si può salvare una voce come file.
- Torrent: si può togliere un singolo file di un torrent, e il clic destro su una riga apre un menu.
- Blocco del traffico: un interruttore del filtro nella finestra.
- Altre correzioni di bug e miglioramenti.

### 2.2.1

- Il modulo «blocco del traffico» non mostra più un avviso quando il filtro si riavvia.

### 2.2.0

- Nuovo modulo «blocco del traffico»: vedi quali programmi vanno in rete e dove, e blocca con un clic un intero programma o un solo suo indirizzo.
- Hop è adattato a macOS 27.
- Riconoscimento del testo: la prima lettura dopo un aggiornamento è immediata, e un'impostazione decide se si apre la finestra.
- Il test di velocità si può fermare prima.

### 2.1.8

- correzioni di bug

## Funzionalità

### Spazi

L'icona ospita fino a quattro schede, e trascini ogni modulo nella scheda che
preferisci: il timer su una, il monitor su un'altra, ciò che apri di rado da
parte. Il pulsante di accensione accanto a un modulo
lo disattiva: mantiene il suo posto e smette di funzionare – niente scorciatoia,
niente segno, niente raccolta in background.

### Timer e cicli

Un conto alla rovescia a matrice di punti che imposti con un solo gesto:
trascina le cifre, digita il tempo come su un microonde, oppure scegli un
preset. Cicli lavoro-pausa (Pomodoro 25/5, 52/17, 90/15 – o i tuoi), un
cronometro, una tasca che conserva un timer in corso mentre ne provi un
altro, e un avviso di fine che può anche mettere in pausa i tuoi media. Quando
il conto alla rovescia finisce, suona una sola volta e le cifre pulsano finché
non azzeri.

<div align="center">
<img src="https://hop.tools/screens/it/timer.webp" width="420" alt="Hop – Timer e cicli">
</div>

→ [Pomodoro timer for Mac](https://hop.tools/features/pomodoro-timer/)

### Monitoraggio del tempo e attività

Le attività si raccolgono in progetti, ognuno con la propria somma, e un
interruttore sopra l'elenco mostra oggi, la settimana o tutto. Un'attività in
corso conta la sessione del momento, da zero; il ✓ accanto la chiude e la riga
torna alla somma del periodo. Apri un'attività e ci sono tutti i suoi tratti:
cambiare la durata o il momento, aggiungere una sessione che nessuno ha
avviato o eliminarne una; le correzioni a mano stanno nello stesso elenco,
così le righe fanno il totale sopra. Se una va troppo a lungo, dopo otto ore
un banner te lo ricorda. Accanto c'è una lista di cose da fare a parte, dove
il completato scende in fondo.

Più attività possono andare insieme, e nella barra dei menu compare l'orologio
avviato per ultimo.

Clicca su un'attività e la riga si apre: il testo completo sulla prima riga, una
descrizione sotto, una stella per i preferiti. Un'attività può avere un
promemoria – giorno, ora e i giorni della settimana che vuoi – e Hop avvisa: un
banner con «posticipa» e «fatto», un suono, un segno nella barra dei menu,
ciascuno attivabile a parte.

**Anche il tuo agente IA può aggiungere attività.** L'elenco è un normale file
JSON e Hop ne raccoglie le modifiche mentre è in esecuzione, così un agente – o
uno script, o tu in un editor di testo – può aggiungere un'attività e vederla
comparire. Hop esegue anche
comandi da un file e capisce i link `hop://`: lo stesso agente, o un comando
rapido costruito su uno di quei link, può avviare un timer, aggiungere
un'attività con promemoria o leggere cosa sta girando. Vedi
[docs/automation.md](../automation.md).

<div align="center">
<img src="https://hop.tools/screens/it/tracker.webp" width="420" alt="Hop – Monitoraggio del tempo e attività">
</div>

→ [Time tracker for Mac](https://hop.tools/features/time-tracker/)

### Niente stop

Tiene sveglio il Mac da 15 minuti a ∞. «lo schermo resta acceso» mantiene acceso anche lo schermo.

Il pulsante del coperchio attiva o disattiva il modo a coperchio chiuso indipendentemente da Awake. non seleziona ∞ e non cambia il timer. ambra significa attivo.

A coperchio chiuso, il modo termina dopo il tempo di sonno del sistema se nessuna app tiene sveglio il Mac. macOS decide quando dormire; il modo delle ventole rimane.

La modalità passa da un servizio in background autorizzato una volta nelle Impostazioni di Sistema. il servizio ripristina da solo sonno e controllo delle ventole: al 10% di batteria senza alimentazione, con un avviso di calore di macOS, subito dopo la chiusura o un crash di Hop, e dopo 90 secondi se Hop non risponde più.

Gli aggiornamenti attendono che entrambi i controlli siano spenti. usa il Mac su una superficie solida e ventilata.

<div align="center">
<img src="https://hop.tools/screens/it/awake.webp" width="420" alt="Hop – Niente stop">
</div>

→ [Keep your Mac awake](https://hop.tools/features/keep-mac-awake/)

### Monitor di sistema

Carico e temperatura di CPU e GPU, memoria e swap, rete, disco, salute della
batteria e consumo energetico – valori in tempo reale con grafici sparkline,
soglie di colore che imposti tu, °C/°F e una riga di uptime. Le letture
arrivano direttamente da macOS e si aggiornano solo mentre la scheda è aperta.
La riga della memoria avvisa anche quando molta memoria è finita su disco, non
solo quando macOS stesso segnala difficoltà.

<div align="center">
<img src="https://hop.tools/screens/it/system.webp" width="420" alt="Hop – Monitor di sistema">
</div>

→ [System monitor for Mac](https://hop.tools/features/system-monitor/)

raffreddamento: automatico / massimo / velocità fissa / per temperatura. Il controllo manuale è disponibile sui Mac compatibili dotati di ventole.

Un servizio autorizzato dall’amministratore controlla le ventole e protegge le sessioni a coperchio chiuso.

gli aggiornamenti attendono che entrambi i controlli siano spenti. usa il Mac su una superficie solida e ventilata.

### Cronologia degli appunti

Le ultime 100 cose copiate (fino a 300) – testo, immagini e file – un clic per
ricopiarle o incollarle direttamente nell'app precedente. I file copiati
vengono ricordati per nome (più file insieme appaiono come «nome +N»), e
incollando torna il file vero e proprio. Le password e gli altri input
nascosti non vengono mai salvati.

La scorciatoia per aprire la cronologia è disattivata per impostazione predefinita. Assegnala in impostazioni → scorciatoie. ⌘1–⌘9 copia un risultato; le frecce e invio selezionano e copiano. Escape chiude la finestra.

<div align="center">
<img src="https://hop.tools/screens/it/clipboard.webp" width="420" alt="Hop – Cronologia degli appunti">
</div>

→ [Clipboard history for Mac](https://hop.tools/features/clipboard-history/)

### Convertitore di file

Trascina sul pannello un gruppo di immagini, PDF, video o audio: JPEG, PNG,
HEIC, AVIF e WebP in uscita; compressione dei PDF; riduzione video in HEVC con
una stima delle dimensioni onesta e in tempo reale prima di convertire. Tutto
viene elaborato in locale. Il video si può anche reinquadrare durante la
conversione – 9:16, 4:5, quadrato o 16:9, ritagliato, con bande o su una copia
sfocata – e la compressione ha un livello suo, così la dimensione promessa è
quella che esce.

Un pulsante prepara la clip per la sua destinazione – reels, feed, tiktok,
shorts o youtube – impostando inquadratura, risoluzione e compressione secondo
il consiglio della piattaforma, con il bitrate risultante accanto al cursore.
MKV e WebM vengono prima reimpacchettati in MP4 (macOS non apre né l'uno né
l'altro) da un piccolo aiutante che si scarica una volta. I documenti Pages,
Numbers e Keynote li esportano in blocco le app stesse: in PDF, oppure in
docx, xlsx e pptx.

Anche le pagine web si convertono: incolla un indirizzo o lascia cadere una
pagina salvata, ed esce in PDF, docx, Markdown, RTF o testo semplice.

<div align="center">
<img src="https://hop.tools/screens/it/converter.webp" width="480" alt="Hop – Convertitore di file">
</div>

→ [File converter for Mac](https://hop.tools/features/file-converter/)

### Gestore delle finestre

Aggancia le finestre a metà, quarti, terzi e al centro con un clic su un
glifo di zona o con una scorciatoia ⌃⌥ – senza app aggiuntive.

<div align="center">
<img src="https://hop.tools/screens/it/windows.webp" width="420" alt="Hop – Gestore delle finestre">
</div>

→ [Window manager for Mac](https://hop.tools/features/window-manager/)

### Torrent

Un client BitTorrent leggero nello stesso pannello: trascina un file
.torrent o incolla un link magnet, scegli esattamente quali file scaricare –
prima o anche durante il download –, metti in pausa, riprendi e fai seeding,
con uno stop facoltativo al ratio 1.0. Il modulo è disattivato per
impostazione predefinita; attivandolo, il motore open source viene scaricato
come piccolo download separato (~26 MB, con firma verificata) che comunica
con Hop solo tramite una porta locale. Hop può anche diventare l'app
predefinita per i file .torrent e i link magnet.

<div align="center">
<img src="https://hop.tools/screens/it/torrents.webp" width="420" alt="Torrent di Hop – client BitTorrent leggero nel pannello della barra dei menu">
</div>

→ [Lightweight torrent client for Mac](https://hop.tools/features/torrent-client/)

### Archivi di file

La riga del modulo apre una finestra, ed è lì che si trascina – ⌘V funziona
anche, con più file insieme. Quello che aggiungi aspetta in un elenco finché non
premi il pulsante: gli archivi vengono estratti, tutto il resto finisce in un
unico archivio. Il risultato va sulla scrivania per impostazione predefinita,
oppure accanto all'originale o in una cartella a scelta. Sono supportati zip,
rar, 7z, tar, tar.gz, tar.bz2, tar.xz e gz; per rar e 7z alla prima occasione si
scarica un piccolo aiutante (~6 MB) con firma verificata. Hop estrae i rar ma
non li crea mai: il formato è proprietario. «Hop come predefinito per gli archivi» nelle impostazioni
propone solo rar quando nessuna app Apple lo gestisce e può riprenderlo dalle app
di terze parti; zip, 7z e i formati nativi restano a Utility Archivio.
Funziona con il modulo nascosto, e la scheda mostra lo stato reale, così non può mai dichiarare un'associazione predefinita che il Finder ha già ceduto a un'altra app. Un doppio clic su un archivio nel Finder lo estrae proprio accanto al file, in una piccola finestra di avanzamento tutta sua, e un errore non lascia dietro nulla di nascosto. I file che Hop apre portano una sua icona con il formato scritto sopra, così una cartella si legge a colpo d'occhio.

<div align="center">
<img src="https://hop.tools/screens/it/archives.webp" width="480" alt="Hop – Archivi di file">
</div>

→ [Unzip rar, 7z and zip on your Mac](https://hop.tools/features/archive-manager/)

### Documenti

Il convertitore ha imparato i documenti: markdown → PDF impaginato da Hop
stesso, file Word (.docx, .doc, .rtf) → PDF o markdown, e il testo di un PDF
come markdown – una pagina scansionata la legge Vision di Apple. Nativo e
offline, senza suite d'ufficio inclusa e senza download.

→ [Document conversion on Mac](https://hop.tools/features/file-converter/)

### Selettore colore

Prendi qualsiasi colore dallo schermo con la lente di sistema: resta in un
elenco, ogni riga con hex, rgb e hsl nella propria colonna – un clic copia
quella notazione. L'ordine non cambia mai sotto il cursore, quanti colori
tenere e quante righe mostrare sono impostazioni, e non serve il permesso di
registrazione schermo: la lente restituisce un colore e basta.

<div align="center">
<img src="https://hop.tools/screens/it/colors.webp" width="420" alt="Hop – Selettore colore">
</div>

→ [Color picker for Mac](https://hop.tools/features/color-picker/)

### Riconoscimento del testo

Inquadra un'area dello schermo, oppure trascina un'immagine nella finestra e
incollane una con ⌘V: il testo e i codici QR escono in una finestra dove si
legge, si corregge e si copia, e finiscono insieme nella cronologia degli
appunti. Le andate a capo restano, così una tabella o un frammento di codice rimane leggibile. Il
riconoscimento è Vision di Apple, tutto su questo Mac.

Se il risultato contiene un indirizzo web compare il pulsante «apri il link»:
il link di un codice QR su una fattura si apre direttamente nel browser, senza
prendere il telefono. Solo indirizzi web: un codice scansionato è input
altrui, quindi un numero, una password Wi-Fi o un biglietto da visita restano
testo semplice.

<div align="center">
<img src="https://hop.tools/screens/it/recognition.webp" width="480" alt="Hop – Riconoscimento del testo">
</div>

→ [Text recognition for Mac](https://hop.tools/features/text-recognition/)

→ [Scan a QR code on your Mac](https://hop.tools/features/scan-qr-code-on-mac/)

### Schermate

Inquadra un'area, cattura la finestra sotto il puntatore o l'intero schermo: l'editor si apre con l'immagine già dentro. Annota con matita, evidenziatore, frecce, forme, passaggi numerati e testo, nascondi ciò che è privato dietro una sfocatura o un mosaico, oppure sfoca tutto TRANNE ciò che stai indicando. Poi salva il file o copialo negli appunti.

La stessa area si riprende con un tasto, che è ciò che serve a una serie di schermate dello stesso schermo. Un'immagine si può vestire per una pagina: sfondo, aria intorno, angoli arrotondati, ombra, cornice del browser e la tua filigrana, in testo o immagine.

<div align="center">
<img src="https://hop.tools/screens/it/shot.webp" width="480" alt="Hop – Editor di schermate">
</div>

→ [Screenshots on Mac](https://hop.tools/features/screenshots/)

### Disegnare sullo schermo

Disegna direttamente sullo schermo durante una chiamata, una registrazione o una revisione: matita, evidenziatore largo che lascia leggibile il testo sotto, frecce, forme e passaggi numerati. L'inchiostro che svanisce se ne va da solo un paio di secondi dopo aver sollevato il puntatore, così non c'è niente da cancellare a metà frase. La lente e la sfocatura funzionano anche sullo schermo in diretta: ingrandisci un dettaglio perché lo vedano tutti in chiamata, oppure copri un nome che non doveva essere lì.

Un interruttore restituisce i clic alle app sottostanti mentre i segni restano sullo schermo, così puoi continuare a lavorare con le tue note davanti. «Salva» e «copia» catturano lo schermo insieme al disegno. Gli altri vedono i segni quando condividi l'intero schermo; una singola finestra condivisa la compone macOS da sé, e nessun livello può entrarci.

<div align="center">
<img src="https://hop.tools/screens/it/annotate.webp" width="480" alt="Hop – Disegno sullo schermo">
</div>

→ [Draw on your screen](https://hop.tools/features/draw-on-screen/)

### Blocco tastiera

Tocca 1, 5 o 15 minuti – oppure ∞ – e tutta la tastiera smette di rispondere,
per pulirla senza spegnere il Mac né chiudere il coperchio. Una copertura
spiega cosa sta succedendo e l'icona nella barra dei menu diventa una tastiera.
Quattro vie d'uscita: il pulsante sulla copertura, il pulsante nel pannello,
aprire il pannello, o tenere esc + shift per cinque secondi. Anche una pressione breve del
tasto di accensione viene ingoiata; tenerlo premuto spegne comunque il Mac,
perché di quello si occupa l'hardware.

<div align="center">
<img src="https://hop.tools/screens/it/keyboard.webp" width="480" alt="Hop – Blocco tastiera">
</div>

→ [Lock your Mac keyboard](https://hop.tools/features/keyboard-lock/)

### Test di velocità

Un tocco misura la connessione con il networkQuality di macOS contro i server Apple – download, upload e reattività, e l'ultimo risultato resta nella riga.

<div align="center">
<img src="https://hop.tools/screens/it/speed.webp" width="420" alt="Hop – Test di velocità">
</div>

→ [Internet speed test for Mac](https://hop.tools/features/internet-speed-test/)

### L'icona nella barra dei menu

L'icona porta piccoli segni: il tempo in corso, l'anti-sospensione, un promemoria che
è suonato, un punto finché una VPN è su (arancione se smette di far passare qualcosa)
e frecce finché i torrent si muovono – a colori o monocromatici, ognuno disattivabile.
Le finestre di Hop compaiono nel Dock finché sono aperte, così un clic ne riporta una
invece di aprire il pannello, e l'icona se ne va con l'ultima finestra.

### Temi, scorciatoie e modalità sicura

Temi scuro e chiaro con texture a grana di pellicola, scorciatoie globali, avvio all'accesso e una modalità sicura che tira fuori l'app da un ciclo di crash – tutto in una finestra di impostazioni.

<div align="center">
<img src="https://hop.tools/screens/it/settings.webp" width="480" alt="Hop – Impostazioni">
</div>

### VPN

Tutte le VPN che il tuo Mac conosce, ciascuna col suo interruptore, di qualunque
fornitore. Hop legge l'elenco direttamente dalle impostazioni di sistema: un
client installato ieri compare da solo, uno rimosso sparisce. Qui non c'è nulla da
aggiungere né da configurare, e nessun supporto dedicato a un fornitore da
aspettare.

Collega e scollega un tunnel senza aprire niente. Finché un tunnel è su, un puntino
sta nell'angolo dell'icona nella barra dei menu, accanto agli altri indicatori
dell'app, così lo vedi anche a pannello chiuso: verde finché il traffico passa nel
tunnel, arancione quando il tunnel è acceso ma non torna indietro nulla. Una
connessione morta in silenzio smette così di sembrare sana, e il pannello indica la
riga di cui si tratta. Clicca il nome e si apre la finestra di quella VPN per le
volte in cui serve – scegliere un paese o cambiare un'impostazione – e quando la
chiudi Hop chiude di nuovo l'app, così non resta nel Dock e nella barra dei menu per
un interruttore che tocchi due volte a settimana. La connessione resta: il tunnel lo
tiene il sistema, non l'app.

La riga mostra ciò che il client stesso dichiara: il nome e, tra parentesi, quello
che la configurazione aggiunge, di solito il paese. Hop non indovina mai il paese
dall'indirizzo del server: il registro dice dove è registrato l'intervallo, non
dove sta la macchina, e un paese sbagliato dichiarato con sicurezza è peggio di
nessuno.

Il punto si può spegnere nelle impostazioni: il modulo e i suoi interruttori funzionano lo stesso.

<div align="center">
<img src="https://hop.tools/screens/it/vpn.webp" width="420" alt="Hop – Interruttori VPN">
</div>

→ [VPN switcher for Mac](https://hop.tools/features/vpn-switcher/)

### Blocco del traffico

Guarda quali programmi sul tuo Mac vanno in rete, e dove – e blocca uno qualsiasi di essi. Ogni programma che si collega compare con gli indirizzi che ha raggiunto. Un clic sulla sua etichetta taglia dalla rete l'intero programma; aprilo, e un singolo indirizzo può essere bloccato da solo – un controllo di licenza, per esempio, mentre il resto del suo traffico passa. Una regola può essere impostata prima ancora che un programma si colleghi: ogni app installata compare nell'elenco, e un elenco di indirizzi caricato da un file (uno per riga, o un file hosts) viene bloccato per tutti i programmi in una volta. La riga nel pannello conta i blocchi; la finestra dietro contiene il resto, e una riga resta dove sta quando la cambi.

Hop fa questo con il filtro di rete che macOS offre proprio per questo compito, lo stesso tipo usato da LuLu e Little Snitch. La prima volta, macOS ti chiede di consentirlo nelle impostazioni di sistema. Il filtro decide al primo pacchetto di una connessione e non guarda mai dentro: blocca un server intero, mai una sua pagina, e Hop non decifra nulla. Se il filtro si ferma, internet continua a funzionare – nulla viene bloccato finché non torna –, e disattivare il modulo ferma i tuoi blocchi, non internet.

Il modulo è attivo di default e resta discreto: senza regole, passa tutto. Chiedere per le nuove connessioni è un'impostazione – attivata, una scheda in alto a destra chiede per una connessione che nessuna regola copre, per quell'indirizzo o per tutto il programma.

<div align="center">
<img src="https://hop.tools/screens/it/network.webp" width="560" alt="Hop – blocco del traffico: programmi, i loro indirizzi, consentito e bloccato">
</div>

→ [App firewall for Mac](https://hop.tools/features/app-firewall/)

### App

Una griglia con i programmi che apri tutto il giorno, a un clic e senza passare
dalla cartella Applicazioni. Premi + e scegli, oppure trascinali dal Finder:
nove per riga, fino a otto righe.

Trascina un'icona per spostarla: una linea gialla mostra tra quali due icone
finirà e le altre si spostano, come in una schermata home. Il pulsante di
modifica avvia l'oscillazione, ogni icona riceve una ✕ e la griglia può avere un
nome proprio; lì si spengono anche i nomi sotto le icone, se riconosci le tue
app a colpo d'occhio. Puoi tenere quante griglie vuoi – il lavoro su uno spazio,
il resto su un altro – ognuna con le sue app.

Le griglie si creano e si eliminano dove sistemi i moduli: nelle impostazioni o
nella tabella dei moduli stessa, dove la ✕ sulla targhetta di una griglia la
cancella per sempre. Una griglia nuova parte vuota e lo dice finché non la
riempi.

<div align="center">
<img src="https://hop.tools/screens/it/apps.webp" width="420" alt="Hop – Griglia di app">
</div>

→ [App launcher for Mac](https://hop.tools/features/app-launcher/)

### Rimuovere app

Trascina un'app sulla riga, o scegliela dall'elenco di tutto ciò che è installato, e se ne va insieme a quello che ha lasciato in una trentina di posti: application support, cache, preferenze, container, launch agent, plug-in, ricevute e il resto. Ogni app dell'elenco mostra quanto pesa, il bundle e i dati separati. Un'app già nel cestino viene comunque riconosciuta: l'identificativo si legge dal bundle che sta lì, o si ricava dai resti che lo nominano.

Niente viene cancellato. Tutto va nel cestino, quindi un errore costa un ripristino e non un file, e ciò che macOS non consegna è detto con il motivo invece di essere saltato in silenzio.

<div align="center">
<img src="https://hop.tools/screens/it/uninstall.webp" width="480" alt="Hop – Rimuovere un'app con tutto ciò che ha lasciato">
</div>

Lo stesso modulo mette ordine senza rimuovere nulla: ogni app che tiene una cache, le più grandi prima; gli installer rimasti in Download, sulla Scrivania e in Documenti; i dati di app cancellate anni fa; e il cestino con la sua dimensione. Una spunta prende un'intera sezione. Anche ciò che lascia stare di proposito è elencato – un container dove cache e dati stanno insieme, i venti giga di una messaggistica compresi: solo la pulizia di quell'app sa quale metà è superflua.

<div align="center">
<img src="https://hop.tools/screens/it/clean.webp" width="480" alt="Hop – Svuotare cache, installer, resti e cestino">
</div>

→ [Uninstall apps on your Mac](https://hop.tools/features/app-uninstaller/)

### Suono

Sceglie dispositivi audio e ne regola il volume. Viene disattivato solo questo microfono; le app con un altro microfono non sono interessate

Registra fino a 10 secondi. Interrompi e ascolta. Il campione resta in memoria fino alla chiusura della finestra. Il predefinito segue i dispositivi selezionati in macOS.

Avvia il mixer per controllare ogni app separatamente. ogni ingresso offre guadagno fino al 200%, riduzione del rumore e bassi. scegli Hop Input nell’app per usare il mix elaborato. il mixer resta attivo dopo la chiusura della finestra; fermalo per liberare gli ingressi.

## Lingue

Bahasa Indonesia, Deutsch, English, Español, Français, Italiano, Nederlands, Polski, Português, Türkçe, Tiếng Việt, Русский, Српски, עברית, العربية, فارسی, اردو, हिन्दी, ไทย, 한국어, 中文, 日本語 – l'app segue la lingua di sistema fin dal primo
avvio.

## Sostieni il progetto

Hop è gratis e resterà tale. Se si guadagna un posto nella tua barra dei menu, un
contributo volontario aiuta a far uscire funzioni nuove e a rifinire quelle che
ci sono: paga il tempo, nient'altro.

**[→ Sostenere Hop](https://web.tribute.tg/d/Nvk)**

## Privacy – e perché i permessi si possono dare tranquillamente

**Hop non raccoglie nulla. Né ora né poi.** Nessun server proprio, nessuna
analytics, nessuna telemetria, nessun account, nessun report di crash. Ogni
permesso qui sotto viene chiesto da macOS solo quando usi la funzione che ne ha
bisogno, ed esiste esattamente per quella – niente viene raccolto per strada.
Non serve crederci sulla parola: l'app è open source, e il codice che dovrebbe
raccogliere semplicemente non c'è. Cerca in questo repository un SDK di tracking
o una chiamata di analytics: non ne troverai.

Tutto gira in locale: nessun server, nessuna analitica, nessun account.
L'app tocca la rete solo per controllare gli aggiornamenti, quando avvii il
test di velocità integrato e – se attivi il modulo torrent – per scaricare
il motore una sola volta e trasportare il traffico torrent stesso. Il
controllo degli aggiornamenti invia la versione che stai usando, e nulla che
identifichi te o il tuo Mac. Gli aggiornamenti e il motore torrent arrivano
come archivi firmati e vengono verificati con una firma Ed25519 prima
dell'installazione.

Il badge `downloads` in alto somma ogni download di ogni file di rilascio: le
immagini disco per Apple Silicon e Intel insieme alle build in zip. Conta ogni
download, quindi un Mac su cui sono state scaricate a mano cinque versioni vale
cinque: l'app ci è arrivata cinque volte. Gli aggiornamenti automatici non
rientrano nella cifra, perché l'updater li prende da hop.tools e non tocca mai
i file di rilascio; non rientrano nemmeno i file di firma che accompagnano uno
zip. Il conteggio è quello di GitHub, tenuto file per file, perciò per
ottenerlo non si misura nulla di te: l'app non invia alcun identificativo e
nessun log di questo sito finisce nel numero.

## Permessi

Hop chiede un permesso solo quando usi davvero la funzione che lo richiede; la
finestra delle impostazioni li elenca tutti con il loro stato attuale:

- **microfono** – consenti l’accesso al microfono nelle impostazioni macOS per misurarne il livello

- **rete – hop.tools** – cercare e scaricare aggiornamenti, più i due
  aiutanti opzionali (motore torrent e archiviatore 7-Zip)
- **rete – torrent, test di velocità** – traffico verso altri peer con il modulo
  torrent attivo; il test usa networkQuality di macOS verso i server di Apple
- **accessibilità** – incollare nell'app sottostante, il gestore finestre e il
  blocco tastiera
- **registrazione schermo** – il riconoscimento del testo quando inquadra
  un'area, le schermate, la lente e la sfocatura del livello di disegno; il
  selettore colore non ne ha bisogno
- **notifiche** – l'avviso del timer e un torrent completato
- **filtro di rete** – una volta, per l'blocco del traffico: macOS ti chiede di consentire il filtro di Hop nelle impostazioni di sistema; quello che vede resta su questo Mac
- **password di amministratore** – una volta, per la modalità a coperchio chiuso
  (pmset gira solo come root)
- **apri all'accesso** – spento finché non lo accendi

Nulla viene chiesto per un modulo che non hai attivato. L'unica richiesta che può arrivare all'avvio è il filtro di rete, una volta, dopo l'aggiornamento che porta l'blocco del traffico: quel modulo è attivo di default. Nessuna analytics, nessuna telemetria, nessun account, nessun report di
crash: hop.tools viene contattato solo per chiedere se esiste una
versione più recente – e per scaricarla, o uno dei due aiutanti opzionali, se
acconsenti. Tutto il resto resta su questo Mac: la cronologia degli appunti, il
tempo registrato, la lista di cose da fare, il testo riconosciuto e i colori.

Ogni permesso qui sopra serve a far funzionare una funzione – e a nient'altro.
Non serve crederci sulla parola: Hop è open source, e il codice che dovrebbe
raccogliere semplicemente non c'è – leggilo in questo repository. La finestra delle
impostazioni dell'app ha una sezione «permessi dell'app» con lo stesso elenco e
lo stato attuale di ciascuno.

L'aggiornamento a 1.10.0 cancella tutti i permessi una volta e li richiede. Un
permesso appartiene a una firma, e quella di Hop è cambiata quando Apple l'ha
firmata: quelli concessi alla firma precedente restavano in elenco ma non
funzionavano più. Da 1.10.0 sopravvivono a un aggiornamento.

Sito web: [hop.tools](https://hop.tools)

## Gratis, ed ecco perché

Hop è completamente gratis: nessuna prova, nessuna versione pro, nessun
acquisto in-app. Niente pubblicità, niente raccolta dati, niente account: non
c'è nulla da monetizzare e nulla da vendere. È un progetto personale: ho creato
Hop per me, lo uso ogni giorno e semplicemente lo condivido. Se ti è utile,
passalo ad altri. E se vuoi contribuire, ora c'è un modo per sostenere Hop –
semplicemente un regalo, senza nulla in cambio.

## Compilare dai sorgenti

Swift Package Manager, macOS 14+, nessuna dipendenza esterna:

```bash
git clone https://github.com/antonyshakirov/hop.git
cd hop
swift build
./scripts/build-app.sh
```

Il flusso di sviluppo, la pipeline di release e la specifica comportamentale
si trovano in [docs/development.md](../development.md) e
[docs/spec.md](../spec.md).

## Sostieni il progetto

Tre modi, tutti graditi:

- **[Sostenere Hop con un contributo](https://web.tribute.tg/d/Nvk)** – va diretto
  in funzioni nuove e correzioni. Volontario, senza premi, senza nulla a
  pagamento: ogni modulo è uguale per tutti.
- **[Mettere una stella al repo](https://github.com/antonyshakirov/hop/stargazers)** –
  è dalle stelle che lo trovano gli altri.
- **[Aprire una issue](https://github.com/antonyshakirov/hop/issues)** – una
  segnalazione o un'idea valgono lo stesso.

## Autore e licenza

Creato da [Anton Shakirov](https://www.antonshakirov.com/en). Rilasciato con
[licenza MIT](../../LICENSE): usalo e modificalo liberamente, conserva la
nota di copyright – spacciare l'app per opera tua è una violazione della
licenza.
