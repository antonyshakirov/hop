<div align="center">

<img src="assets/icon/hop-icon-app.svg" width="96" alt="Hop app icon – four-line asterisk">

# Hop

**2.6.3**

- Clipboard: an expanded list can always be collapsed again.
- Monitor: on Apple Silicon the processor temperature comes from the core sensors, the same as in the cooling window, and graphics have their own reading.
- Monitor: the disk row can show free space instead of used.

**2.6.2**

- First-run wizard: Skip leads to one summary screen with everything that is on, and the new hotkeys step has a master switch, so the panel key can be turned off.
- Settings → Automation connects an AI agent (Claude Code, Codex, Cursor, VS Code and other programs): Hop shows the ready command or config block, and the agent can then set timers, add tasks and turn the tracker on. It works through hopctl mcp, an MCP server.
- Tracker: export your history as CSV or JSON.
- Settings and the handbook have search, and there is a command palette.
- Small fixes: names on the shelf fit under their icons, and the agent bridge uses less CPU.

**2.6.1**

- Lid mode keeps the Mac awake even if another app turns sleep back on.
- The monitor shows how many CPU cores are busy, for example 8/10.
- Timer: when it ends, add 5 minutes from its notification. The tracker shows your streak of active days.
- Shift-click opens a clipboard entry, the shelf takes files and folders, and hidden modules come back to their old place. In screenshots, the blur settings bar always stays on screen.

**2.6.0**

- New prompter module: shows text to read over your screen while you stream or present.
- Fixed closed-lid and cooling bugs.
- The uninstaller removes App Store apps: it asks for the administrator password instead of Full Disk Access.
- Fixed other small bugs.

**2.5.10**

- Lid mode stays on when you open the lid again, however long it was closed.

**2.5.9**

- Lid mode stays on until you turn it off, its time runs out, or the Mac sleeps or shuts down.
- The torrent removal menu fits on one line. The cooling notice appears only after a manual fan mode ends.

**2.5.8**

- Commands from AI agents always reach Hop, even when a test build of Hop is installed next to it.

**2.5.7**

- With the lid closed and the screen off, Awake and the lid switch no longer turn off after 90 seconds. If a safeguard turns the lid switch off, Awake keeps running.

**2.5.6**

- Starting the audio mixer and stopping Hop Mix no longer pause Hop. The mixer shows that it is starting from the click.

**2.5.5**

- Controls respond on click: the closed-lid button, cooling modes, VPN, the network filter, keyboard lock, launch at login and stopping the speed test. A refused change turns back with its reason.
- Removing apps, emptying the Trash, installing an update and snapping windows no longer pause Hop.

**2.5.4**

- Battery temperature is hidden when unavailable. Charge and charging status stay visible.

**2.5.3**

- Personal plugins: import your own packages in Settings. Each starts disabled and asks for access before it runs.
- Cooling modes apply when selected, and the monitor shows the confirmed mode. Macs without fans say so.
- The lid switch and Awake timer work independently.
- Hover clipboard entries to preview text or images. Its shortcut is off by default.

[SDK](docs/plugins/sdk-v1.md) · [create your own plugin](docs/plugins/authoring.md)

**A tiny menu bar companion for macOS: timer, time tracker, to-dos,
keep-awake, system monitor, clipboard history, file converter, window
manager, a lite torrent client, screenshots, drawing over the screen, text
recognition and more. You switch on the ones you need and
arrange them across up to four tabs on the icon. One click, and everything
you need is right there.**

[![Latest release](https://img.shields.io/github/v/release/antonyshakirov/hop)](https://github.com/antonyshakirov/hop/releases/latest)
[![Downloads](https://img.shields.io/endpoint?url=https%3A%2F%2Fhop.tools%2Fapi%2Fhop%2Fdownloads&color=ffd60a)](https://hop.tools/api/hop/downloads)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
![Platform](https://img.shields.io/badge/macOS-14%2B-black)
[![Stars](https://img.shields.io/github/stars/antonyshakirov/hop?style=social)](https://github.com/antonyshakirov/hop/stargazers)

[Local verification](docs/local-verification/README.md)

<a href="https://trendshift.io/repositories/213776"><img src="https://trendshift.io/api/badge/trendshift/repositories/213776/daily?language=Swift" alt="Trendshift: Swift repository of the day" width="250" height="55"></a>

⭐ Hop needs 225 stars to get into the official Homebrew catalog, and every star brings it closer.

📣 Follow Hop on [Instagram](https://www.instagram.com/hop.tools/) and [X](https://x.com/hoptools).

[![Support the project](https://img.shields.io/badge/support%20the%20project-555?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0iI0ZGNDUzQSI%2BPHBhdGggZD0iTTEyIDIxLjM1bC0xLjQ1LTEuMzJDNS40IDE1LjM2IDIgMTIuMjggMiA4LjUgMiA1LjQyIDQuNDIgMyA3LjUgM2MxLjc0IDAgMy40MS44MSA0LjUgMi4wOUMxMy4wOSAzLjgxIDE0Ljc2IDMgMTYuNSAzIDE5LjU4IDMgMjIgNS40MiAyMiA4LjVjMCAzLjc4LTMuNCA2Ljg2LTguNTUgMTEuNTRMMTIgMjEuMzV6Ii8%2BPC9zdmc%2B)](https://web.tribute.tg/d/Nvk)

[Bahasa Indonesia](docs/readme/README.id.md) · [Deutsch](docs/readme/README.de.md) · **English** · [Español](docs/readme/README.es.md) · [Français](docs/readme/README.fr.md) · [Italiano](docs/readme/README.it.md) · [Nederlands](docs/readme/README.nl.md) · [Polski](docs/readme/README.pl.md) · [Português](docs/readme/README.pt.md) · [Türkçe](docs/readme/README.tr.md) · [Tiếng Việt](docs/readme/README.vi.md) · [Русский](docs/readme/README.ru.md) · [Српски](docs/readme/README.sr.md) · [עברית](docs/readme/README.he.md) · [العربية](docs/readme/README.ar.md) · [فارسی](docs/readme/README.fa.md) · [اردو](docs/readme/README.ur.md) · [हिन्दी](docs/readme/README.hi.md) · [ไทย](docs/readme/README.th.md) · [한국어](docs/readme/README.ko.md) · [中文](docs/readme/README.zh.md) · [日本語](docs/readme/README.ja.md)

<img src="https://hop.tools/screens/en/overview.webp" width="360" alt="Hop panel – menu bar timer with dot-matrix display, presets and work-rest cycles">

</div>

Hop lives in your Mac's menu bar and replaces a handful of small utilities:
a Pomodoro-style timer, a time tracker with a to-do list, a caffeinate-style
sleep blocker, a system monitor, a clipboard manager, a drag-and-drop file
converter, a window snapper, an app firewall and a lite torrent client – one lightweight
native app, with the modules you use arranged across up to four tabs on the
icon.


## Download

- **[Hop.dmg](https://github.com/antonyshakirov/hop/releases/latest/download/Hop.dmg)** – open and drag `Hop.app` into Applications (recommended)
- Homebrew: `brew install --cask antonyshakirov/tap/hop`
- `Hop-x.y.z.zip` – the same app as a plain archive (used by the built-in updater); see the [latest release](https://github.com/antonyshakirov/hop/releases/latest)
- Fast mirror: [hop-dl.b-cdn.net/products/hop/Hop.dmg](https://hop-dl.b-cdn.net/products/hop/Hop.dmg)

Hop is signed with an Apple Developer ID and notarized by Apple, so macOS
opens it like any other app. The source is public, and built-in updates are
verified with Ed25519. Requires macOS 14 or newer.

### 2.4.6

### 2.4.5

- menu bar: choose disk space, memory, battery and other readings
- settings: modules are grouped by purpose
- panel: the height fits each tab

### 2.4.4

- Time tracker: restored keyboard editing of recorded durations.
- Time fields accept only digits and colons, with matching text and placeholder alignment.

### 2.4.3

- Torrents: skipped files are no longer created or changed.
- Time tracker: changing a session's duration keeps its exact start time.

### 2.4.1

- Clicking the menu-bar icon again hides the panel.
- Number fields keep edits when switching between settings.
- One tab hides the top row. Right-click the icon for settings and quit.

### 2.3.2

- System monitor: memory and graphics load light the problem badge in the menu bar, and graphics load has its own thresholds.
- Awake: the session and running with the lid closed come back after an update.

### 2.3.1

- With two displays, the panel stays at the menu bar when its content is taller than the screen.

### 2.3.0

- Hop finds and clears the leftovers of apps that were not removed completely.
- macOS 27: improved compatibility.
- Clipboard: a right click on an entry can save it as a file.
- Torrents: remove a single file of a torrent, and a right click on a row opens a menu.
- Traffic blocking: a filter switch in its window.
- Other bug fixes and improvements.

### 2.2.1

- The "traffic blocking" module no longer shows a pop-up when its filter restarts.

### 2.2.0

- New module "traffic blocking": see which programs go online and where, and block a program or a single address of it with one click.
- Hop is adapted to macOS 27.
- Text recognition: the first reading after an update is instant, and a setting decides whether a reading opens its window.
- The speed test can be stopped early.

### 2.1.8

- On macOS 27, the panel fits the selected tab and closes when you click outside it.

## Features

### Spaces

The icon holds up to four tabs, and you drag each module into whichever tab
you like – the timer on one, the monitor on another, the things you rarely
open tucked away. The power button beside a module turns it off: it keeps its place and stops
running – no key, no badge, nothing collected in the background.

### Timer & cycles

A dot-matrix countdown you set in one gesture: drag the digits, type the
time like on a microwave, or pick a preset. Work-rest cycles (25/5 Pomodoro,
52/17, 90/15 – or your own), a stopwatch, a stash that keeps a running timer
while you try another one, and a finish alert that can also pause your media.
When the countdown ends it plays a single sound and the digits pulse until
you reset it.

<div align="center">
<img src="https://hop.tools/screens/en/timer.webp" width="420" alt="Hop – Timer & cycles">
</div>

→ [Pomodoro timer for Mac](https://hop.tools/features/pomodoro-timer/)

### Time tracker & to-dos

Tasks can be grouped into projects, each carrying the sum of its own, and one
switch above the list shows today, this week or all of it. A task that is
running counts the stretch you are in, from zero; the ✓ beside it closes that
stretch and the row goes back to the period's sum. Open a task and every
stretch of time it collected is listed: change how long one ran or when it
happened, add a session nobody pressed play for, or delete one – hand
corrections sit in the same list, so the lines always add up to the total
above them. Leave one running too long and a banner reminds you after eight
hours. A separate to-do list sits alongside, with finished items sinking to
the bottom.

More than one task can run at once, and the menu bar shows the clock started
last.

Click any task to open it: the full text on the first line, a description
underneath, a star to mark a favourite. A to-do can also carry a reminder – a
day, a time, and any weekdays you want it to repeat on – and Hop tells you when
it is due with a banner you can snooze or tick off, a sound, a mark in the menu
bar, whichever of the three you leave switched on.

**Your own AI agent can add tasks too.** The list is a plain JSON file and Hop
picks up changes to it while it runs, so an agent – or a script, or you in a text
editor – can append a task and watch it appear. Hop also performs commands from a
file and answers `hop://` links, so that same agent – or a Shortcut you build
around one – can start a timer, add a task with a reminder, or read what is
running. Confirmed protocol-2 requests add explicit results and safe retries for
tasks, timers and time tracking; the installed capability file determines support.
See [docs/automation.md](docs/automation.md).

<div align="center">
<img src="https://hop.tools/screens/en/tracker.webp" width="420" alt="Hop – Time tracker & to-dos">
</div>

→ [Time tracker for Mac](https://hop.tools/features/time-tracker/)

### No sleep

Keeps the Mac awake from 15 minutes to ∞. “display stays on” also keeps the screen lit.

The lid button turns on closed-lid mode. It does not select ∞ or change the timer. Amber means active.

Closed-lid mode lasts until the Mac would fall asleep on its own: when the Awake timer runs out or you turn Awake off, the mode turns off with it. Opening and closing the lid never turns it off. It also ends when you turn it off, quit Hop, or the Mac really sleeps or shuts down.

Closed-lid mode runs through a background service approved once in System Settings. The service restores sleep and fan control on its own: at 10% battery on battery power, when macOS reports overheating, and right after Hop quits or crashes.

Updates wait until closed-lid mode and manual fan control are off. use the Mac on a firm, ventilated surface.

<div align="center">
<img src="https://hop.tools/screens/en/awake.webp" width="420" alt="Hop – No sleep">
</div>

→ [Keep your Mac awake](https://hop.tools/features/keep-mac-awake/)

### System monitor

In Settings > menu bar, choose and reorder system readings and module states.
Show them side by side or in turn; keep the existing icon-only mode when preferred.


CPU and GPU load and temperature, memory and swap, network, disk, battery
health and power draw – live values with sparkline charts, color thresholds
you set yourself, °C/°F, used or free disk space, and an uptime line. Readings come straight from macOS
and update only while the tab is open. The memory row also speaks up when a
lot of memory has gone to disk, and not only when macOS itself reports being
short.

Battery temperature appears only when macOS supplies a reading. Charge and
charging status remain visible when temperature is unavailable.

<div align="center">
<img src="https://hop.tools/screens/en/system.webp" width="420" alt="Hop – System monitor">
</div>

→ [System monitor for Mac](https://hop.tools/features/system-monitor/)

The monitor opens cooling controls: automatic, maximum, fixed RPM or a CPU
temperature curve, wherever the Mac exposes a supported fan interface. Actual
fan ranges bound every setting; a Mac without supported fans stays read-only.
Choose a mode to apply it immediately; fixed-speed sliders show current speed,
target and range separately. The monitor names a confirmed manual mode beside
Cooling. Known fanless Macs explain that they have no fans; a failed reading
shows a separate retry state.
Open cooling directly from monitor settings; the adjacent switch only hides or
shows its panel row. Reported RPM remains visible on read-only fan interfaces.
An administrator-approved background service restores automatic control after
a lost connection or heartbeat. The same service protects closed-lid sessions
with battery, thermal and time limits. Updates wait for these controls to stop
and restore before replacing the service.

### Clipboard history

The last 100 (up to 300) things you copied – text, images and files – one
click to copy back or paste straight into the previous app. Copied files are
kept by name (several at once show as "name +N"), and pasting puts the actual
file back. Passwords and other concealed input are never stored.

The shortcut for opening history is off by default. Assign it in settings → hotkeys. ⌘1–⌘9 copies a result; arrows and return select and copy. Escape closes the window.

Hover over a text entry to preview its text or an image for a thumbnail.
The preview appears after half a second, fits its content and truncates long text.

<div align="center">
<img src="https://hop.tools/screens/en/clipboard.webp" width="420" alt="Hop – Clipboard history">
</div>

→ [Clipboard history for Mac](https://hop.tools/features/clipboard-history/)

### File converter

Drop a batch of images, PDFs, videos or audio onto the panel: JPEG, PNG, HEIC,
AVIF and WebP out; PDF compression; HEVC video shrinking with a live, honest
size estimate before you convert. Everything is processed locally. Video can
also be reframed as it converts – 9:16, 4:5, square or 16:9, cropped to fill,
padded, or laid over a blurred copy of itself – and the squeeze has a level of
its own, so the size promised before you convert is the size you get.

One button sets a clip up for where it is going – reels, feed, tiktok, shorts
or youtube – writing the frame, the resolution and the squeeze from what the
platform itself recommends, with the resulting bitrate shown beside the dial.
MKV and WebM are repacked into MP4 first (macOS opens neither) by a small
helper that downloads once. Pages, Numbers and Keynote documents are exported
in batches by the apps themselves – PDF, or docx, xlsx and pptx.

Web pages convert too: paste an address or drop a saved page, and it comes
out as PDF, docx, Markdown, RTF or plain text.

<div align="center">
<img src="https://hop.tools/screens/en/converter.webp" width="480" alt="Hop – File converter">
</div>

→ [File converter for Mac](https://hop.tools/features/file-converter/)

### Window manager

Snap windows to halves, quarters, thirds and center with a click on a zone
glyph or a ⌃⌥ hotkey – no extra app needed.

<div align="center">
<img src="https://hop.tools/screens/en/windows.webp" width="420" alt="Hop – Window manager">
</div>

→ [Window manager for Mac](https://hop.tools/features/window-manager/)

### Torrents

A lite BitTorrent client in the same panel: drop a .torrent file or paste a
magnet link, pick exactly which files to download – before or even during
the download – pause, resume and seed, with an optional stop at ratio 1.0.
The module is off by default; enabling it fetches the open-source engine as
a small separate download (~26 MB, signature-verified) that talks only to
Hop over a local port. Hop can also become the default app for .torrent
files and magnet links.

<div align="center">
<img src="https://hop.tools/screens/en/torrents.webp" width="420" alt="Hop torrents – lite BitTorrent client in the menu bar panel">
</div>

→ [Lightweight torrent client for Mac](https://hop.tools/features/torrent-client/)

### File archives

The module's row opens a window, and that window is where you drop things –
⌘V works too, several files at once. What you add waits in a list until you
press the button: archives are unpacked, anything else is packed into one
archive. Results land on the Desktop by default, or next to the original, or in
any folder you choose. zip, rar, 7z, tar, tar.gz, tar.bz2, tar.xz and gz are
covered; rar and 7z fetch a small signature-verified helper (~6 MB) the first
time one turns up. Hop unpacks rar but never creates it – the format is
proprietary. "Hop as the default for archives" in settings offers only rar when
no Apple app owns it, and can take rar back from third-party apps; zip, 7z and
the native formats stay with Archive Utility. It works with the module hidden, and the card
shows the real state, so it can never claim a default Finder has given away. Double-clicking an archive in Finder unpacks it right beside the file, in a small progress window of its own, and a failed job leaves nothing hidden behind. Files Hop opens carry its own icon with the format written across it, so a folder of them reads at a glance.

<div align="center">
<img src="https://hop.tools/screens/en/archives.webp" width="480" alt="Hop – File archives">
</div>

→ [Unzip rar, 7z and zip on your Mac](https://hop.tools/features/archive-manager/)

### Documents

The converter learned documents: markdown to PDF laid out by Hop itself, Word
files (.docx, .doc, .rtf) to PDF or markdown, and a PDF's text pulled out as
markdown – a scanned page is read with Apple's Vision. Native and offline,
with no office suite bundled and nothing to download.

→ [Document conversion on Mac](https://hop.tools/features/file-converter/)

### Color picker

Pick any color on screen with the system loupe and it stays in a list, each row
carrying hex, rgb and hsl in its own column – click one of the three and that
notation is copied. The order never changes under the cursor, the list length
and its visible rows are settings, and no screen-recording permission is
needed: the loupe hands back one color and nothing else.

<div align="center">
<img src="https://hop.tools/screens/en/colors.webp" width="420" alt="Hop – Color picker">
</div>

→ [Color picker for Mac](https://hop.tools/features/color-picker/)

### Text recognition

Frame an area of the screen, or drop a picture into the window and paste one
with ⌘V: the text and any QR codes inside come out in a window you can read,
edit and copy from, and land in the clipboard history at the same time. Line
breaks are kept, so a table or a code snippet stays readable. Recognition is
Apple's Vision, entirely on this Mac.

A reading that holds a web address gets an "open link" button, so the link
inside a QR code on a bill opens in your browser without reaching for a phone.
Web addresses only: a scanned code is untrusted input, so a phone number, a
Wi-Fi password or a contact card stays plain text.

<div align="center">
<img src="https://hop.tools/screens/en/recognition.webp" width="480" alt="Hop – Text recognition">
</div>

→ [Text recognition for Mac](https://hop.tools/features/text-recognition/)

→ [Scan a QR code on your Mac](https://hop.tools/features/scan-qr-code-on-mac/)

### Screenshots

Frame an area, take the window under the pointer or a whole screen, and the
editor opens with the picture already in it. Mark it up with a pencil, a
marker, arrows, shapes, numbered steps and text, hide what nobody needs to see
behind a blur or a mosaic — or blur everything EXCEPT the part you are pointing
at. Then save the file or copy it to the clipboard.

The same rectangle can be taken again with one key, which is what a series of
screenshots of one screen usually needs. A shot can be dressed for a page: a
background, air around the frame, rounded corners, a shadow, a browser window
bar — and your own watermark, in text or as an image.

<div align="center">
<img src="https://hop.tools/screens/en/shot.webp" width="480" alt="Hop – Screenshot editor">
</div>

→ [Screenshots on Mac](https://hop.tools/features/screenshots/)

### Draw over the screen

Draw straight on the screen during a call, a recording or a review: a pencil, a
wide marker that leaves the text under it readable, arrows, shapes and numbered
steps. Ink that fades on its own disappears a couple of seconds after you lift
the pointer, so nothing has to be cleaned up mid-sentence. The loupe and the
blur work on the live screen too: magnify a detail so everyone on the call sees
it, or cover a name that should not have been there.

One switch hands the clicks back to the apps underneath while the marks stay on
screen, so you can keep working with your notes in front of you. Save or copy
captures the screen together with the drawing. The marks are visible to other
people when you share the whole screen; a single shared window is composited by
macOS alone and no layer can join it.

<div align="center">
<img src="https://hop.tools/screens/en/annotate.webp" width="480" alt="Hop – Drawing over the screen">
</div>

→ [Draw on your screen](https://hop.tools/features/draw-on-screen/)

### Keyboard lock

Tap 1, 5 or 15 minutes – or ∞ – and the whole keyboard stops responding, so it
can be wiped without shutting the Mac down or closing the lid. A cover explains
what is happening and the menu-bar icon turns into a keyboard. Four ways out:
the cover's button, the panel's button, opening the panel, or holding esc + shift for
five seconds. A short press of the power key is swallowed too; holding it
still forces the Mac off, because that is handled in hardware.

<div align="center">
<img src="https://hop.tools/screens/en/keyboard.webp" width="480" alt="Hop – Keyboard lock">
</div>

→ [Lock your Mac keyboard](https://hop.tools/features/keyboard-lock/)

### Speed test

One tap measures your connection through macOS's own networkQuality, against
Apple's servers – down, up and responsiveness, with the last result kept in the
row.

<div align="center">
<img src="https://hop.tools/screens/en/speed.webp" width="420" alt="Hop – Speed test">
</div>

→ [Internet speed test for Mac](https://hop.tools/features/internet-speed-test/)

### The menu bar icon

The icon carries small badges: the running time, keep-awake, a reminder that fired, a
dot while a VPN is up (orange if it stops passing anything) and arrows while torrents
move – colored or monochrome, each switchable. Hop's own windows appear in the Dock
while they are open, so a click brings one back instead of opening the panel first,
and the icon leaves with the last window.

### Themes, hotkeys and safe mode

Dark and light themes with a film-grain texture, global hotkeys, launch at login,
and a safe mode that recovers the app from a crash loop – everything lives in one
settings window.

<div align="center">
<img src="https://hop.tools/screens/en/settings.webp" width="480" alt="Hop – Settings">
</div>

### VPN

Every VPN your Mac knows about, with a switch each – whatever the brand. Hop
reads the list straight from system settings, so a client you installed
yesterday appears on its own and one you removed disappears; there is nothing to
add or configure here, and no per-vendor support to wait for.

Switch a tunnel on and off without opening anything. While one is up, a small dot sits
in the corner of the menu bar icon, next to the app's other indicators, so you can see
it with the panel closed. It is green while traffic is going through the tunnel and
turns orange when the tunnel is on but nothing is coming back through it, so a
connection that quietly died stops looking like a working one – and the panel marks
the row it means. Click a name and that VPN's own window opens for the times you need
it – to pick a country or change a setting – and Hop quits the app again once you
close the window, so it never sits in the Dock and the menu bar for a switch you touch
twice a week. The connection stays up: the tunnel is held by the system, not by the
app.

The row shows what the client itself reports – its name, and in brackets what the
configuration adds, usually the country. Hop never guesses the country from the
server's address: the address registry says where a range is registered, not
where the machine stands, and a wrong country stated confidently is worse than
none.

The dot can be switched off in settings – the module and its switches go on working without it.

<div align="center">
<img src="https://hop.tools/screens/en/vpn.webp" width="420" alt="Hop – VPN switches">
</div>

→ [VPN switcher for Mac](https://hop.tools/features/vpn-switcher/)

### Traffic blocking

See which programs on your Mac go online, and where – and block any of them.
Every program that connects shows up with the addresses it reached. One click on
its label cuts the whole program off the network; open it, and one address can be
blocked on its own – a license check, say, while the rest of its traffic goes
through. A rule can be set before a program ever connects: every installed app is
listed, and a list of addresses loaded from a file (one per line, or a hosts file)
is blocked for every program at once. The panel row counts the blocks; the window
behind it holds the rest, and a row stays where it is when you change it.

Hop does this with the network filter macOS provides for exactly this job, the
kind LuLu and Little Snitch use. The first time, macOS asks you to allow it in
System Settings. The filter decides at the first packet of a connection and never
looks inside: it blocks a whole server, never one page on it, and Hop decrypts
nothing. If the filter ever stops, the internet keeps working – nothing is blocked
until it is back – and turning the module off stops your blocks, not the internet.

The module is on by default and stays quiet: with no rules, everything goes
through. Asking about new connections is a setting – switched on, a card at the
top right asks about a connection no rule covers, for that address or the whole
program.

<div align="center">
<img src="https://hop.tools/screens/en/network.webp" width="560" alt="Hop – traffic blocking: programs, their addresses, allowed and blocked">
</div>

→ [App firewall for Mac](https://hop.tools/features/app-firewall/)

### Apps

A grid of the programs you open all day, one click away without a trip to the
Applications folder. Press + and pick them, or drag them in from Finder; nine fit across a row, up to eight rows.

Drag an icon to move it – a yellow line shows which two icons it will land
between and the rest shuffle around it, like a home screen. The edit button
starts the wobble, where each icon gets a ✕ and the grid can be given a name of
its own; the names under the icons can be switched off there too, if you know
your apps by sight. Keep as many grids as you like – work on one space,
everything else on another – each with its own apps.

Grids are made and unmade where you arrange the modules – settings, or the
module table itself, where the ✕ on a grid's chip deletes it for good. A new
grid starts empty and says so until you fill it.

<div align="center">
<img src="https://hop.tools/screens/en/apps.webp" width="420" alt="Hop – App grid">
</div>

→ [App launcher for Mac](https://hop.tools/features/app-launcher/)

### Uninstall apps

Drop an app on the row, or pick it from the list of everything installed, and it
goes together with what it left in about thirty places – application support,
caches, preferences, containers, launch agents, plug-ins, receipts and the rest.
Each app in the list shows what it weighs, the bundle and its data apart. An app
already in the Trash is still recognised: its identifier is read from the bundle
sitting there, or worked out from the leftovers that spell it out.

Nothing is deleted. Everything moves to the Trash, so a mistake costs a restore
rather than a file, and whatever macOS refuses to hand over is named with the
reason instead of quietly skipped.

<div align="center">
<img src="https://hop.tools/screens/en/uninstall.webp" width="480" alt="Hop – Uninstall an app with everything it left behind">
</div>

The same module cleans up without removing anything: every app holding a cache,
biggest first; installers left in Downloads, on the Desktop and in Documents; the
data of apps removed long ago; and the Trash with its size. One tick takes a whole
section. What it deliberately leaves alone is listed too – a container where cache
and data share one folder, a messenger's twenty gigabytes among them, since only
that app's own cleanup knows which half is disposable.

<div align="center">
<img src="https://hop.tools/screens/en/clean.webp" width="480" alt="Hop – Clear caches, installers, leftovers and the Trash">
</div>

→ [Uninstall apps on your Mac](https://hop.tools/features/app-uninstaller/)

### Sound

Choose sound devices and control their volume. Microphone mute affects this device only; apps using another microphone are unaffected.

Records up to 10 seconds; stop, then listen. The sample stays in memory until this window closes. System default follows the devices selected in macOS.

In Output, enable app volume to control each app's listening level and mute,
pin apps, arrange them and select an output for each. Settings survive closing
the window and restarting Hop. An unavailable assigned output pauses listening
until that device returns; it never falls back to the Mac speakers.

Input contains the selected microphone's system controls and a temporary check.
Optional Hop Mix combines selected microphone and app sources, with independent
send levels, into one virtual microphone for another app. Choose Hop Mix there.
Closing Sound stops Hop Mix and deletes the check recording from memory; app
listening continues in the background. No noise suppression or voice boost is applied.

## Languages

Bahasa Indonesia, Deutsch, English, Español, Français, Italiano, Nederlands, Polski, Português, Türkçe, Tiếng Việt, Русский, Српски, עברית, العربية, فارسی, اردو, हिन्दी, ไทย, 한국어, 中文, 日本語 – the app follows your system language out of
the box.

## Support the project

Hop is free and always will be. If it earns a place in your menu bar, a
voluntary contribution keeps new features coming and the existing ones
polished – it pays for the time this takes, nothing else.

**[→ Support Hop](https://web.tribute.tg/d/Nvk)**

## Privacy – and why the permissions are safe to give

**Hop collects nothing. Not now, not later.** No server of its own, no
analytics, no telemetry, no accounts, no crash reports. Every permission below
is asked by macOS only when the feature that needs it is actually used, and each
one exists so that feature can work – nothing is collected on the side. You do
not have to take this on trust: the app is open source, so the code that would
do the collecting simply is not there. Search this repository for a tracking SDK
or an analytics call and you will not find one.

Everything runs locally: no server, no analytics, no accounts. The app only
touches the network to check for updates, when you run the built-in speed
test, and – if you enable the torrent module – to fetch the engine once and
move the torrent traffic itself. That update check sends the version you are
running, and nothing that identifies you or your Mac. Updates and the
torrent engine are delivered as signed archives and verified with an Ed25519
signature before installing.

The `downloads` badge at the top adds up every download of every release file —
the Apple Silicon and Intel disk images together with the zip builds. Each
download counts, so a Mac that took five versions by hand stands for five: the
app arrived there five times. Automatic updates are not in the figure, because
the updater fetches them from hop.tools and never touches the release files;
neither are the signature files that come along with a zip. The count is
GitHub's own, kept per file, so producing it measures nothing about you — the
app sends no identifier, and no log of this site goes into the number.

## Permissions

Hop asks for a permission only when the feature that needs it is actually used,
and the settings window lists them all with their current state:

- **microphone** – allow microphone access in macOS settings to check its level

- **network – hop.tools** – update checks and downloads, plus the two
  optional helpers (the torrent engine and the 7-Zip archiver)
- **network – torrents, speed test** – peer traffic while the torrent module is
  on; the speed test runs macOS's own networkQuality against Apple's servers
- **accessibility** – pasting into the app underneath, the window manager and
  the keyboard lock
- **screen recording** – text recognition while it frames an area, screenshots,
  and the loupe and the blur on the drawing layer; the color picker does not
  need it
- **notifications** – the timer's alert and a finished torrent
- **network filter** – once, for traffic blocking: macOS asks you to allow Hop's
  filter in System Settings; what it sees stays on this Mac
- **administrator password** – once, for the closed-lid mode (pmset is root-only)
- **launch at login** – off unless you turn it on

Nothing is asked for a module you have not turned on. The one request that can
come at launch is the network filter, once, after the update that brings network
access: that module is on by default. There is no analytics, no telemetry, no account and no crash
reporting: hop.tools is contacted only to ask whether a newer version
exists – and to download it, or one of the two optional helpers, if you say yes.
Everything else stays on this Mac: the clipboard history, tracked time, the
to-do list, recognized text and picked colors.

Every permission above exists so a feature can work, and for nothing else. You
do not have to take that on trust: Hop is open source, so the code that would
have to do the collecting simply is not there – read it in this repository. The
settings window has an "app permissions" page with the same list and each
permission's current state.

Updating to 1.10.0 clears every permission once and asks for it again. A
permission belongs to a code signature, and Hop's changed when Apple signed it,
so the ones granted to the old signature were listed but no longer worked. From
1.10.0 on they survive an update.

Website: [hop.tools](https://hop.tools)

## Free, and why

Hop is completely free – no trial, no pro tier, no in-app purchases. No ads,
no data collection, no accounts: there is nothing to monetize and nothing to
sell. It is a personal project – I built Hop for myself, use it every day, and
share it. If it is useful, pass it on. And if you'd like to chip in, there is
now a way to support Hop – purely a gift, with nothing locked behind it.

## Building from source

Swift Package Manager, macOS 14+, no external dependencies:

```bash
git clone https://github.com/antonyshakirov/hop.git
cd hop
swift build
./scripts/build-app.sh
```

Development installs that include this service require notarization as well:
`HOP_NOTARIZE=1 ./scripts/build-app.sh --install --dev`. The installer restores
and unregisters an idle service before replacing the development app; an active
hardware session blocks the install.

Dev workflow, release pipeline and the behavioral spec live in
[docs/development.md](docs/development.md) and [docs/spec.md](docs/spec.md).

## Support the project

Three ways, all of them welcome:

- **[Support Hop with a contribution](https://web.tribute.tg/d/Nvk)** – it goes
  straight into new features and fixes. Voluntary, no perks, no paywalled
  anything: every module is the same for everyone.
- **[Star the repo](https://github.com/antonyshakirov/hop/stargazers)** – stars
  are how other people find it.
- **[Open an issue](https://github.com/antonyshakirov/hop/issues)** – a bug
  report or an idea is worth as much as either of the above.

## Author & license

Made by [Anton Shakirov](https://www.antonshakirov.com/en). Released under
the [MIT license](LICENSE): use and modify freely, keep the copyright
notice – passing the app off as your own work is a license violation.
