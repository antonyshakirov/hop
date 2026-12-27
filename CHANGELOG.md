# Hop - version history

## 2.6.3 - 2026-12-27

- Clipboard: an expanded list can always be collapsed again.
- Monitor: on Apple Silicon the processor temperature comes from the core sensors, the same as in the cooling window, and graphics have their own reading.
- Monitor: the disk row can show free space instead of used (thanks, @twentythrill).

## 2.6.2 - 2026-12-13

- First-run wizard: Skip leads to one summary screen with everything that is on, and the new hotkeys step has a master switch, so the panel key can be turned off.
- Settings → Automation connects an AI agent (Claude Code, Codex, Cursor, VS Code and other programs): Hop shows the ready command or config block, and the agent can then set timers, add tasks and turn the tracker on. It works through hopctl mcp, an MCP server (thanks, @espetro).
- Tracker: export your history as CSV or JSON.
- Settings and the handbook have search, and there is a command palette (thanks, @espetro).
- Small fixes: names on the shelf fit under their icons, and the agent bridge uses less CPU.

## 2.6.1 - 2026-12-12

- Lid mode keeps the Mac awake even if another app turns sleep back on.
- The monitor shows how many CPU cores are busy, for example 8/10.
- Timer: when it ends, add 5 minutes from its notification. The tracker shows your streak of active days.
- Shift-click opens a clipboard entry, the shelf takes files and folders, and hidden modules come back to their old place. In screenshots, the blur settings bar always stays on screen.
- VPN: L2TP/IPSec configurations now connect from the switch instead of failing on a missing shared secret (thanks, @wfinken).

## 2.6.0 - 2026-12-03

- New prompter module: shows text to read over your screen while you stream or present.
- Fixed closed-lid and cooling bugs.
- The uninstaller removes App Store apps: it asks for the administrator password instead of Full Disk Access.
- Fixed other small bugs.

## 2.5.10 - 2026-11-30

- Lid mode stays on when you open the lid again, however long it was closed.

## 2.5.9 - 2026-11-25

- Lid mode stays on until you turn it off, its time runs out, or the Mac sleeps or shuts down.
- The torrent removal menu fits on one line. The cooling notice appears only after a manual fan mode ends.

## 2.5.8 - 2026-11-24

- Commands from AI agents always reach Hop, even when a test build of Hop is installed next to it.

## 2.5.7 - 2026-11-23

- With the lid closed and the screen off, Awake and the lid switch no longer turn off after 90 seconds. If a safeguard turns the lid switch off, Awake keeps running.

## 2.5.6 - 2026-11-18

- Starting the audio mixer and stopping Hop Mix no longer pause Hop. The mixer shows that it is starting from the click.

## 2.5.5 - 2026-11-18

- Controls respond on click: the closed-lid button, cooling modes, VPN, the network filter, keyboard lock, launch at login and stopping the speed test. A refused change turns back with its reason.
- Removing apps, emptying the Trash, installing an update and snapping windows no longer pause Hop.
- Closed-lid help, README and site describe when the service gives sleep back: 10% battery on battery power, overheating, right after Hop quits or crashes, and after 90 seconds if Hop stops responding.

## 2.5.4 - 2026-11-18

- System monitor: hide unavailable battery temperature without hiding charge or charging status.

## 2.5.3 - 2026-11-18

- Personal plugins customize native panel layout, colors and timer behavior. Import packages manually in Settings; every plugin starts disabled and requires permission approval. There is no official third-party catalog or bundled plugin collection.
- Cooling modes apply on selection. Fixed-speed sliders show current speed, target and range; the monitor shows only a confirmed manual mode. Improved bounded fan takeover, target readback and return to macOS; known fanless Macs have an explicit explanation.
- The closed-lid switch and Awake timer are independent. Closed-lid mode releases after the system idle timeout when no app prevents sleep; battery, heat and crash safeguards remain active.
- Clipboard entries show bounded text or image previews on hover. Its shortcut is disabled by default and can be enabled or cleared in Settings.

## 2.5.2 - 2026-11-16

- Clipboard: hover to preview text or an image. Previews fit their content and truncate long text.
- Closed-lid mode switches faster with system confirmation. Errors appear under Awake.
- Switching audio outputs no longer blocks the menu or Quit while an old audio engine is released.
- The permission banner for cooling and closed-lid mode updates when you reopen the panel.

## 2.5.1 - 2026-11-16

- The permission banner for cooling and closed-lid mode updates when you reopen the panel.

## 2.5.0 - 2026-11-16

- Cooling: choose macOS control, maximum speed, fixed RPM or a CPU temperature curve on supported fans. Open the controls from the system monitor and hide their row in monitor settings.
- Keep Awake: an administrator-approved service releases closed-lid mode on low battery, excessive heat, session expiry or loss of contact with Hop. Updates wait until closed-lid mode and manual cooling stop.
- Clipboard: open history with ⌘⇧C, search, and copy a result with ⌘1–⌘9 or Return.
- Fixed pending closed-lid duration changes and recovery before starting another session.

## 2.4.6 - 2026-11-14

## 2.4.5 - 2026-11-12

- Panel: fix stale height after switching between spaces of different sizes.

- Menu bar: choose disk space, memory, battery and other readings, reorder them and show them together or in rotation.
- Settings: modules are grouped by purpose, with panel order retained within each group.

## 2.4.4 - 2026-11-06

- Time tracker: restored keyboard editing of recorded durations.
- Time fields accept only digits and colons, with matching text and placeholder alignment.

## 2.4.3 - 2026-11-05

- Torrents: skipped files and folders are no longer created during selective downloads.
  Existing unselected files keep their contents and size, including shared pieces.
- Hop updates the signed torrent engine before starting torrents.
- Time tracker: changing a recorded session's duration preserves its exact start time.

## 2.4.2 - 2026-11-03

- Time tracker: text fields request keyboard activation when editing begins.
- Time tracker: tasks and projects can be dragged by name in scrolling lists.
  Tasks dropped on a project keep their recorded time and history.

## 2.4.1 - 2026-10-29

- Clicking the menu-bar icon again hides the panel.
- Number fields keep their edits when moving between settings.
- With one tab, the panel hides its settings and quit row. Both actions remain
  in the menu-bar icon's right-click menu.

## 2.4.0 - 2026-10-28

- New Sound module: per-app volume, mute and output-device selection. Enable once; app levels remain active
  after the Sound window closes and resume on the next launch.
- Hop Mix combines the selected microphone and app audio into one virtual input
  for calls and recording, with separate source levels. Enable it explicitly and
  choose Hop Mix in the receiving app; closing Sound stops its captures.
- Sound: Output and Input tabs share one window. Microphone controls affect only
  the selected device; short microphone checks stay in memory until the window closes.
- Sound: percentage editing starts on click and ends when focus leaves the field;
  the number and percent sign share the same colour.
- Sound: separate microphone and speaker indicators in the menu bar, with no
  empty space when either mixer is off. Indicators can be hidden in settings.
- Sound: pin input sources, collapse other sources and hide unused entries.
  Restore hidden sources from the expanded list without enabling them.
- Onboarding: Sound has its own illustrated screen. The 2.4 news card can show
  or hide the module without starting either mixer.
- AI: timers, stopwatch, to-dos and time tracking with confirmation of the exact
  action; results are saved.
- Settings: keep only the Hop icon in the menu bar, without corner indicators
  or countdowns.
- Torrents: choose to remove the list entry, also trash its original .torrent
  file, or delete everything including downloaded files.
- Closing Hop's windows through the Dock leaves the menu-bar app running.
- System monitor: restore battery health on macOS 27.

## 2.3.2 - 2026-10-02

- System monitor: memory and graphics load light the problem badge in the menu bar.
  Memory counts when swap passes its red threshold or macOS reports critical pressure;
  graphics load has its own thresholds, the "gpu %" row in the monitor settings.
  On a Mac without a graphics sensor of its own, the graphics row shows the temperature
  of the chip it shares with the processor.
- Keep-awake and running with the lid closed come back after an update relaunches Hop.

## 2.3.1 - 2026-10-01

- With two displays, the panel stays at the menu bar when its content is taller
  than the screen, and the rest scrolls inside. The expanded clipboard list
  measures its height against the same screen.

## 2.3.0 - 2026-10-01

- Removing apps: Hop finds apps that were not removed completely - by the records
  their installers left - and clears what remains, several at once. Leftovers carry
  the program's name and open onto their files, so some can be kept. While the disk
  is read, a line says why macOS may ask about other apps' data.
- macOS 27: clicking in the panel no longer makes the windows under it flicker,
  tooltips show while another app is in front, and file pickers open above the panel.
- Clipboard: a right click on an entry offers copy, paste into the window below and
  save as a file, which asks where.
- Torrents: a single file of a torrent can be removed, keeping or trashing what was
  downloaded; the removal choices say what they delete; a right click on a row opens
  a menu.
- "Network access" is now "traffic blocking", with a filter switch in its window:
  switched off, everything goes through and the rules wait. Off reads grey in the panel.
- Cmd-Q with a Hop window open closes the window and keeps Hop in the menu bar.
- Clearer names in the settings (window layout, internet speed), a hint on every
  module, the window-zone hotkeys on the module's own page, a 10-minute timer preset,
  and a paused timer points at reset when a template is clicked.
- A running clock in the menu bar costs less: the icon is redrawn only when it changes.

## 2.2.1 - 2026-09-30

- The "network access" module no longer shows a pop-up when its filter restarts,
  for example after an update. The module row in the panel still shows it.

## 2.2.0 - 2026-09-29

- New module "network access": every program that goes online shows up with the
  addresses it reached, and a program or a single address of it can be blocked with
  one click. Rules can be set before a program connects, loaded from a file of
  addresses or a hosts file, and saved to one. It works through the network filter
  macOS provides, asked for once in System Settings; if the filter stops, the
  internet keeps working. The module is on by default and blocks nothing until you
  make a rule.
- Hop is adapted to macOS 27.
- Text recognition: the first reading after an update is instant, and a setting
  decides whether a reading opens its window or only copies the text.
- The speed test can be stopped early; it keeps what it measured.
- Switching back to a space with a long clipboard history is faster.
- The About page links to Hop on Instagram and X.

## 2.1.8 - 2026-09-28

- On macOS 27, the panel fits the selected tab instead of leaving empty space below it.
- The main panel closes when you click outside it while another app has keyboard focus.
- Pasting a clipboard item into another app waits until that app is active.

## 2.1.7 - 2026-09-28

- On macOS 27, panel actions respond to the first click even while another app
  has keyboard focus. This includes switching spaces and opening task rows.
- The macOS 27 build has been checked against the recent panel dismissal,
  project-name focus and low-battery alert fixes.

## 2.1.6 - 2026-09-27

- The panel stays open when switching Hop tabs.
- Typing a project name keeps the caret in the field.
- A low battery lights the menu bar alert only when the new "count low battery" switch is on.
- Share Hop from the menu bar icon's menu, the About page or the last onboarding step.

## 2.1.5 - 2026-09-21

- The clipboard keeps a long copy whole. A book, a log or a page of source used
  to come back as its first twenty thousand characters; now it comes back as
  what was copied, up to 64 MB an entry.
- Hop no longer holds a processor core when a menu bar manager such as Ice is
  running. The icon was being redrawn without pause. Starting Hop now also ends
  any older copy of it still running, so an update installed by hand leaves
  nothing behind.
- The speed test measures the download and the upload one after the other, the
  way speedtest.net and every other consumer test does. Measured together, as
  the system tool does by default, the upload of a normal home line comes out
  about three times low. Its help page says so.
- To-dos: hold command and click the ✕ to delete a task without being asked
  twice. Command and return adds the task and closes the field.
- To-dos: a task ticked off leaves the list the next day, into a file beside it.
  There is a switch on the to-do settings page.

## 2.1.4 - 2026-09-17

- An empty settings window no longer opens on its own.

## 2.1.3 - 2026-09-17

- Removing a torrent did not always finish properly. It now always does, and a
  torrent whose file was moved out of the download folder no longer starts
  downloading it again.

## 2.1.2 - 2026-09-17

- Bug fixes.

## 2.1.1 - 2026-09-17

- Hold fn and control to draw on the screen without opening anything. The
  pointer turns into a pencil, you draw on every display, and when you let go
  the drawing fades away and clicks go back to the app underneath. Hop never
  takes the focus, and any other key cancels the gesture and does its usual
  job. The chord, the colour and the width are set on the draw on screen page,
  and any chord can be recorded there.
- A new install arranges its panel in the setup wizard. One screen shows the
  tabs as columns: drag a module onto another tab or a column to reorder the
  tabs, the same table as in settings, where it can be changed later.

## 2.1.0 - 2026-09-15

- Torrents that stop finding peers, as they could after a long sleep, recover on
  their own. A download could sit at zero speed with no peers until it was
  removed and added back; Hop now notices and restarts the engine for you. The
  engine is updated to a newer version on first use, which reaches trackers that
  turned the old one away. While a torrent re-checks its files after a start,
  its row says so instead of counting the checked bytes as downloaded.
- Hop takes screenshots and opens them in an editor. Frame an area, take the
  window under the pointer or a whole screen, then mark the picture up with a
  pencil, a marker, arrows, shapes, numbered steps and text, bring a loupe over
  the detail that matters and blur what nobody else should read. A shot can be
  dressed for a page with a background, rounded corners, a shadow, a browser
  window bar and your own watermark, and goes to the clipboard or to a file. The
  same rectangle is taken again with one key.
- Hop draws over the live screen. The same tools work straight on top of
  whatever is open, ink that fades lifts itself a couple of seconds after the
  stroke, and the loupe and the blur work there too. One switch hands the clicks
  back to the apps underneath while the marks stay, and save or copy captures
  the screen together with the drawing, and Escape puts the layer away. Other
  people see the marks when the whole screen is shared; a single shared window is
  composited by macOS alone.
- Serbian, Arabic, Hebrew, Persian and Urdu are in the app. The last four run
  right to left, and the panel and every window lay out that way with them.
- The shortcuts now spell what they do: ⌃⌥S takes a screenshot, ⌃⌥D draws on
  screen, ⌃⌥T is the timer, ⌃⌥A keeps the Mac awake, ⌃⌥C converts and
  compresses, ⌃⌥F opens file archives, ⌃⌥U uninstalls apps, ⌃⌥K locks the
  keyboard, ⌃⌥O picks a colour and ⌃⌥H opens Hop itself. Every module that
  opens with a key now has one out of the box; eight window zones moved to the
  number row to make room, and every shortcut is still rebindable in settings.
- A module no longer costs anything while the panel is shut. One torrent in the
  list held 4.2% of a core with nothing on screen, and none of that was the
  transfer - it was the panel being rebuilt for rows nobody could see. Every
  module that lives only in the panel now waits until something is drawing it;
  the menu bar keeps up regardless, and windows of their own carry on as before.
  Measured with a torrent loaded, panel shut: 4.2% of a core before, 1.1% after.
- The drop plates in the converter, archive, text recognition and uninstaller
  windows open a file picker when you click them, and say so on hover. Dropping
  files still works everywhere, and so does pasting where a window took it; a
  click is simply one more way, and the converter and archive pickers take whole
  folders as readily as files.
- Text recognition without the screen recording permission asks for it every
  time you try: the hotkey or the button asks macOS and opens Hop's permissions
  page. Once Hop has reset its entry since it started, "grant access" opens the
  list in System Settings instead of asking again.
- The text recognition window gets out of the way while you frame an area on
  screen and comes back with the text once it is read, so it no longer covers
  what you are trying to select.
- An app, a rich-text bundle or a bundle-format Pages document dropped on the
  converter arrives as one item. It used to be opened like a folder and fill the
  list with its insides, and one sitting inside a dropped folder went missing.
  A large folder no longer freezes the window while it is read.
- A web page that the Mac runs out of memory on fails in the converter with a
  message instead of spinning for ever, and a page too long to picture is
  refused rather than growing until the Mac starts swapping.
- The quality number beside a converter dial can be typed. Drag the dial for a
  rough setting or click the figure and enter the exact one; Escape puts back
  what was there. Thanks to Roman Timchenko for both.
- The welcome wizard on a new Mac stays until it is finished. Quitting it, or
  the restart that follows granting a permission, used to count as finishing it:
  the next launch skipped the rest of the wizard and showed the what's-new card
  meant for people updating. It now opens again on the step it was left on.

## 2.0.3 - 2026-09-07

- An open panel with a running timer costs half what it did. The outline around
  the pause button used to fade in and out, and every frame of that fade
  re-measured the whole panel. The outline now simply stays lit. Measured on a
  release build with the same timer running: 15.1% of a core before, 7.1% after.
- A timer running with the panel open costs a third of what it did. The panel is
  one view, so a second passing rebuilt every module on it to move two figures;
  the digits keep their own time now and the rest of the panel is told only when
  something other than the second has changed. Measured on a release build with
  the same timer running, panel open: 7.0% of a core before, 2.3% after.
- A Mac left unable to sleep gets it back. Lid mode undoes itself when the
  awake session ends and when Hop quits, but a crash ran neither, and the Mac
  then never slept again with nothing to say why. Hop now puts it back the next
  time it starts.

## 2.0.2 - 2026-09-07

- A running timer costs a tenth of what it did once the panel has been opened.
  The panel keeps its view tree alive from the first time it is shown, and a
  clock ticking into it rebuilt the whole panel every second behind a closed
  popover. A second of the clock now reaches the menu-bar label, which is what
  shows it, and the panel only while the panel is on screen; the ring that
  breathes around the pause button stands still while nobody is looking.
  Measured on a release build with the same timer running: 12.95% of a core
  before, 1.2% after.
- The fourth space starts with a tray. Its three neighbours are one closed shape
  each, and a tool glyph sat denser than all of them. Only the default moved: a
  panel already arranged keeps the icon it has, and the icon picker holds the
  rest.

## 2.0.1 - 2026-09-07

- The what's-new card is written for the person who can actually see it. That
  card is only ever shown to somebody who updated: a fresh install marks every
  card read during setup. Two of its lines described the first run and the layout
  a new install gets, which is exactly what its readers do not have. It is three
  lines now, about what changed for somebody who was already using Hop, and the
  button that closes it says "okay".
- No card offers to switch a module on any more. Such a card has one honest
  reader, somebody who was using Hop before that module existed, and everybody
  else has already chosen: an old user arranged their panel by hand, a new one
  answered the same question during setup. A card returns only for a module that
  did not exist before the release it appears in, and it retires itself once
  everything it offers is already in the panel.
- Turkish and Polish are in the app.
- The number of languages is not printed anywhere - not in the app, not in a
  readme heading, not on the site. What is printed is the list of names.

## 2.0.0 - 2026-09-06

- The first run sets Hop up. Only a fresh install sees it: a Mac that has been
  running Hop keeps its arrangement and its settings, and the wizard never
  opens there. A screen per group of modules shows each one at
  work - a finished conversion, a torrent at 69%, a locked keyboard, a staged
  monitor curve - and the modules picked there are switched on. Every permission
  is asked for on one page, with a screen of its own for what Hop does and does
  not collect. Nothing opens over the wizard, and quitting halfway brings it
  back on the same step.
- A new install starts with four spaces: the timer, keep-awake, clipboard, vpn,
  keyboard lock, recognition, converter and windows on the first; the monitor,
  internet and torrents on the second; the tracker and to-dos on the third; and
  archives, the uninstaller and the eyedropper on a fourth of their own. A panel
  that has already been arranged is left exactly as it is. The module list in
  settings now follows the panel's own order rather than a list of its own.
- The converter takes web pages. Paste an address or drop a saved page, and it
  comes out as PDF, DOCX, Markdown, RTF or plain text. A page that never
  finishes loading fails instead of holding the queue.
- Several tracked tasks run at the same time, and the menu bar shows the clock
  started last.
- Memory and swap are coloured separately in the monitor: the used figure
  follows the system's memory pressure, the swap figure the share of RAM that
  went to disk.
- Every module's opening paragraph was rewritten to say what the module lets you
  do, with the formats and the figures, in every language Hop speaks.
- Korean, Thai, Vietnamese, Hindi and Indonesian are in the app. The handbook,
  the onboarding and the what's-new block are translated in all of them.
- A running timer no longer holds a quarter of a CPU core. The clock ticks four
  times a second so it ends on time, but it now tells the interface only when
  the second changes, so the panel and the menu-bar label are drawn once instead
  of four times; a clipboard row folds its text into one line once instead of on
  every redraw; and the temperature sensors are resolved once instead of every
  five seconds. Measured with a timer running: 25-33% of a core before, 0.8-3.4%
  after.
- Updates arrive from a second server. A download asks hop.tools first and
  ru.hop.tools after it, so a copy that cannot reach one of them still gets its
  update; the manifest, the build, its signature and the downloadable helpers
  all follow the same rule. Nothing is trusted more for being nearer - the
  Ed25519 signature is checked before anything is installed, with the same key
  on every host.

## 1.10.0 - 2026-09-03

- Settings became a window: a sidebar instead of tabs inside the panel, a page
  per module saying in two sentences what it does, every hotkey in one place,
  and about, what's new and the handbook alongside them.
- The handbook is back in the app - the full instructions for every module,
  no longer only a page on the site.
- Permissions live on one page: what is granted, what is not, and a button that
  asks for it right there instead of sending you to a switch that is already on.
  Updating to this version clears every permission once and asks again - a
  permission belongs to a signature, and Hop's changed when Apple signed it.
  From here on they survive an update.
- The keyboard lock proves itself. The cover goes up only once the keys have
  actually gone quiet, the check repeats every second for as long as the lock
  stands, the countdown bar tells the truth, and the Dock no longer floats over
  a locked screen.
- Nothing fails in silence: a feature stopped by a missing permission says so in
  one line, and that line is the button that asks for it.
- A right click on the icon opens the handbook and about, not only settings.

## 1.9.1 - 2026-08-31

- Hop carries an Apple Developer ID and Apple's notarisation, so macOS opens it
  without the warning a first install used to show. The signature is new, which
  makes Hop a new app to macOS: the permissions granted before are gone, and Hop
  asks for each one again when it needs it.
- VPN state is taken from the system the moment it changes, so the dot in the
  menu bar follows a connection going up or down without a wait. It holds for
  clients that leave their interface standing after the session itself is gone.
- A card at the top of the panel names what a new version brought, with the full
  notes one button away. It arrives with the update, keeps to a couple of
  showings and leaves on its own.

## 1.9.0 - 2026-08-29

- Projects and history in the tracker. Tasks can be grouped into projects, each
  with its own sum, and one switch above the list shows today, this week or all
  of it. Open a task and every stretch of time it collected is listed: change how
  long one ran or when it happened, add a session nobody pressed play for, or
  throw one away. A star lifts a task to the top of its own list. The row counts
  the run you are in, from zero, and the ✓ beside it closes the run - the
  period's sum comes back and the next start begins at zero.
- One button for where the video is going: reels, feed, tiktok, shorts or
  youtube sets the frame, the resolution and how hard to squeeze, from what the
  platform itself recommends. The dial says the bitrate it means, in megabits,
  so what is being traded is visible.
- MKV and WebM at last. macOS opens neither, so Hop repacks them into MP4 first,
  copying the picture across untouched, and everything else works as usual. A
  small helper downloads once, the first time one is converted.
- Pages, Numbers and Keynote: drop a pile of them in and they come out as PDF,
  or as DOCX, XLSX and PPTX. The documents are exported by the apps themselves,
  so the result is what "export to…" gives, formulas included.
- Smaller things: an image asked for in the format it already is, at full
  quality, is copied instead of re-encoded (it used to come back several times
  heavier); durations are always written in full, h:mm:ss; and the converter's
  settings line up in one column.

## 1.8.0 - 2026-08-04

- Video can be reframed for where it is going: 9:16 for reels and stories, 4:5
  or square for a feed, 16:9 for the rest. A picture of another shape is cropped
  to fill, padded, or laid over an enlarged blurred copy of itself, whichever is
  chosen. The frame's short side is the resolution already picked, and nothing
  is ever upscaled - 720p footage asked for a 540-wide reel comes out 405×720
  rather than an invented 1080×1920.
- Compression actually compresses, and by an amount you set. The system's export
  presets take no bitrate and their highest-quality setting re-encoded ordinary
  footage back to about its original size, so the switch changed almost nothing.
  Hop now drives the encode itself with an average bitrate worked out from frame
  size, frame rate, codec and a 1–100 dial. On a 14.7 MB test clip: 2.4 MB at
  20, 4.5 MB at 55, 9.1 MB at 90.
- The size forecast is arithmetic instead of a trial encode, so it answers
  instantly and follows the frame as well as the dial. Measured against real
  encodes it lands within 2–12%.
- The output container follows the source: an mp4 comes out an mp4. Changing it
  does nothing for size and is now a deliberate choice; a format the system
  cannot write into its own container becomes mp4.
- A timer and a tracked task share the menu bar instead of the countdown always
  winning. They hold the line for five seconds each with a glyph in front of the
  digits saying which is speaking, and hand over through an eased fade. A clock
  stopped while the panel is open keeps its place instead of leaving the padded
  space empty.
- PDF into markdown is between 1.3× and 8.4× faster for the same result. The
  type sizes now come from a walk of the page's own content stream rather than
  from laying the whole page out with every font resolved; the complete reading
  still runs for rotated pages, text drawn inside form objects, and any page
  where fewer than nine tenths of the lines are matched.
- The converter's progress bar is weighted by bytes rather than by file count,
  video reports its own fraction from inside the encode and PDF compression
  reports one per page. Bar, percentage and label turn green together when the
  work is done.
- A finished batch plays its own sound, and a button in the footer opens the
  folder the files went to with one of them already selected - wherever they
  actually went.
- Formats macOS cannot open at all (MKV, WebM, WMV, FLV, and WMA among audio)
  are named as unsupported the moment they are dropped, instead of sitting in a
  group with a convert button that was always going to fail.
- Resolution chips no longer disappear: choosing 540p used to hide 1080p and
  720p. Every resolution is always drawn, and the ones the source has no pixels
  for are dimmed in place. A video row also reads "718p → 404p" - the source and
  what the current settings will actually produce.
- The gpu card in the system monitor carries a chart of its own in the product
  screenshots. The card is drawn whenever the Mac reports a gpu load, and the
  synthesized history behind the screenshots had no gpu series in it, so every
  monitor picture kept a blank strip under the row.

## 1.7.1 - 2026-07-31

- The dot on the menu-bar icon turns orange when a tunnel is up but nothing is
  coming back through it, so a connection that quietly died stops looking like a
  working one. The stalled tunnel's own switch in the panel takes the same
  colour, so it is clear which one is meant. The verdict is read from packet
  counters rather than byte counters: the byte figures the system reports are
  rounded and lag behind, while the packet figures agree with `netstat` to the
  unit. Known limit: with no network at all the same verdict appears for the few
  seconds before macOS moves the session out of Connected, and a tunnel whose
  traffic flows while particular hosts stay unreachable is not detected - that
  cannot be told apart without asking a third party.
- The dot keeps its colour with the panel closed. It used to freeze at whatever
  was true when the panel was last open, which meant a tunnel that fell over out
  of sight kept its green.
- Leftovers belonging to a program you still have installed are no longer
  offered for removal. On a real Mac seven of the eight rows had an owner, so
  the section was mostly noise.
- The cleanup window reads shorter: the note repeated under every row is gone,
  because the heading above them already says what they are.

## 1.7.0 - 2026-07-30

- Removing apps - a new module. Drop an app on the row, or pick it from the list
  of everything installed, and it goes together with what it left in about
  thirty places: application support, caches, preferences, containers, launch
  agents, plug-ins, receipts and the rest. Every app in the list shows what it
  weighs, the bundle and its data apart, and the list sorts by name or by size.
  An app already in the Trash is still recognised, so a half-finished removal can
  be finished. Nothing is deleted: it all moves to the Trash, and whatever macOS
  refuses to hand over is named with the reason instead of quietly skipped.
- Clearing the cache - the same module, removing nothing. Every app holding a
  cache, biggest first; installers left in Downloads, on the Desktop and in
  Documents; the data of apps removed long ago; and the Trash with its size. One
  tick takes a whole section. What it deliberately leaves alone is listed too: a
  container where cache and data share one folder, because only that app's own
  cleanup knows which half is disposable.
- Intel Macs run Hop again, as their own download. Each build carries only the
  code its processor runs, so neither is heavier than it was, and both are signed
  with the same certificate - a permission you grant survives every update.
- A VPN switched off stays off. Switching one off used to last seconds, because
  its own on-demand rules brought the tunnel straight back; off now takes the
  service out of the network set until you switch it on yourself. A setting
  restores the old behaviour.
- Apps: choose how many icons a grid puts in a row - three to nine, eight by
  default - in the grid's edit mode, beside its name.
- Copied text can be saved as a file. A new icon in the clipboard writes an entry
  as txt, md, pdf or docx, by default onto the Desktop and named after the text
  itself. The converter also turns a PDF into a Word file.
- Every control says what it does on hover, with its own numbers in it: a preset
  says what 90 sets, a cycle says what 25/5 ×4 runs, a lock chip says what 15 and
  ∞ mean, and the timer's digits explain how they are edited while showing what
  they read.
- Hop keeps no HTTP cache of its own and throws away the one it had. The scrub
  ratchet stays a ratchet under a fast drag. The uninstaller's window opens
  before its scan does.
- Fixes: the menu-bar icon no longer disappears against a bar of the other
  colour, Cyrillic text copies out of a generated PDF correctly, a grid of apps
  that refused to delete deletes, and the first screen no longer asks about
  modules you have just chosen.

## 1.6.0 - 2026-07-29

- A VPN module. Every VPN your Mac knows about gets a switch in the panel,
  whatever the brand - the list comes straight from system settings, so a client
  you install appears on its own and one you remove disappears. A green dot in
  the corner of the menu-bar icon while a tunnel is up. Click a name and that
  VPN's own window opens for the times you need it; close the window and Hop
  quits the app, so it never sits in the Dock for a switch you touch twice a
  week - the connection stays, because the tunnel is held by the system.

- Tasks open. Click a to-do (or a tracker task) and the row expands into a card:
  the full text on the first line, a description below it, and Return adds a line
  in either. Both lists gained a comment, so the address, the phone number or the
  reason lives with the task instead of in its title.
- To-dos take a reminder. Pick a day and a time, optionally repeat it on any
  weekdays you like, and Hop tells you when it is time - a banner with "snooze"
  and "done", a sound, a mark in the menu bar, each switchable on its own. A
  repeating task comes back as unfinished on its next round. A reminder that
  already went off leaves its time struck through in the list, so a banner you
  missed still left a trace.
- Which day the week starts on follows your region and can be set by hand - the
  US counts from Sunday, most of Europe from Monday.
- Favourites: a star on any task, and a setting per list to float starred tasks
  to the top. With it off the star is just a mark and nothing moves.
- A line that mixes two distant alphabets - say Japanese and Russian in one
  sentence - is now read correctly too. Recognition notices when a word came out
  as a jumble of two scripts, asks a second time for the alphabets on the picture,
  and keeps each word from whichever reading could actually make it out. Pictures
  without such a line are untouched and just as fast as before.
- Text recognition reads every script on the screen. It used to be told to look
  for your interface language and English only, so a Japanese or Chinese page
  came back as nonsense; now Vision detects the writing itself and a screen
  carrying six alphabets at once comes out in all six. Settings can still pin one
  language when you always read the same one and want the faster pass.
- Hop can be driven from outside. Two plain JSON files next to its data - one it
  performs commands from, one it publishes its state to - plus `hop://` links, so
  your own AI agent, a script or a Shortcut can drive nearly the whole app: the
  timer and stopwatch, time tracking, adding a task with a reminder and a repeat,
  keeping the Mac awake for a while, lid mode, the keyboard lock, snapping the
  front window anywhere, the speed test, the eyedropper, recognition, the
  clipboard. A task written straight into the file now shows up while the app is
  running instead of waiting for a restart.
- An apps module: a grid of the programs you keep at hand, eight across and up to
  eight rows. Drag an icon and a yellow line shows which two icons it will land
  between; the names under the icons can be switched off; and you can keep as
  many grids as you like, each with its own name.
- Every module in the panel starts on the same left line. Several of them used to
  set their own horizontal inset, and the edges did not agree with each other.
- The first-run screen puts every module switch in one grid instead of a
  carousel, so the whole set is visible at once.
- Fixes: the strike line no longer jumps when a task is ticked, and the
  reminder's clock fields stop hopping and validate as you type.

## 1.5.2 - 2026-07-28

- Hop's own windows - the converter, archives, recognition, settings and the
  rest - now appear in the Dock while they are open. A window that could not be
  reached from the Dock had to be found through the panel every time, and the
  panel is the whole app when all you wanted back was the converter. The icon
  appears with the first window and leaves with the last, so an app with
  nothing open still shows nothing; a click on it brings the window back, even
  a minimized one. Settings → general can turn it off for anyone who runs a
  menu-bar app precisely so that nothing appears down there.
- The memory row speaks up when a lot of memory has gone to disk. Its colour
  had been left entirely to macOS's own memory-pressure signal, which answers
  "am I struggling to hand out pages right now" and nothing else: pages pushed
  to swap that stay cold cost the system nothing, so a 24 GB machine holding
  9.4 GB of swap still read as normal, in green. The row now takes the worse of
  that signal and swap measured against physical RAM, with a threshold back in
  monitor settings - yellow at a quarter of RAM on disk, red at half. Swap is
  compared to RAM rather than to the swap file, whose size macOS changes on
  demand. This is not the old rule returning: that one coloured on
  (used + swap) ÷ RAM starting at 110%, a sum with no physical meaning.
- Text recognition offers to open a web address it read. Framing a QR code on
  the Mac rather than pointing a phone at it is worth doing precisely because
  the link can be followed here, in the browser that is already signed in;
  until now the payload only landed in the clipboard history as text. The
  button takes the accent and copy steps back, and the address stays in the
  field above so the destination is read before the click. http and https only:
  a scanned code is untrusted input, and every other scheme is a lever for
  whoever printed it. Phone numbers, Wi-Fi credentials and contact cards stay
  plain text. The whole reading is searched, so an address printed in a
  screenshot opens the same way.
- The "select on screen" action is a dashed marquee instead of a camera in a
  viewfinder. The camera's body packed a dark clot into a 12pt glyph, heavy
  beside the outline icon sharing its row; the marquee is the shape being drawn
  on screen anyway, and it now measures the same box as its neighbour.
- The empty torrent row stays hidden once hidden. Keeping it away required the
  engine's installer to be in exactly one state, so the answer only held while
  that happened to be true: a fresh launch after an update, a download in
  flight or a failed fetch each put the row back. The rule now lives in HopCore
  with tests and no longer consults the engine at all.

## 1.5.1 - 2026-07-27

- Archives claim only rar. Earlier versions took every archive type Hop could
  read, including the ones Archive Utility already opens; Hop now asks for rar
  alone, never overrides an Apple app, and settings can hand back whatever an
  older version claimed. If a future macOS learns rar, the offer disappears by
  itself.
- Opening an archive from Finder extracts it beside the archive itself, whatever
  the module's "where to save" setting says - that setting is for dragging and
  pasting. A small progress window of its own appears at once, closes when every
  archive is done, and stays with a plain reason when one fails. Several
  archives opened together share one helper download instead of racing.
- A terminated extraction no longer leaves a hidden folder that looked like an
  empty result. Staging carries a launch identity, orphans from earlier runs are
  swept before the next job and at startup, and every exit removes its own
  directory.
- Every file type Hop opens now has its own document icon with the format
  written across it - TORRENT, RAR, ZIP, 7Z, TAR, GZ, TGZ, BZ2, XZ - instead of
  a wall of identical app tiles that said nothing about the files underneath.
- Monitor: the memory figure matches Activity Monitor exactly. Purgeable pages
  were being counted as cache and speculative pages twice, which pulled the
  number under the system's by up to a gigabyte depending on the workload.
- Monitor: temperature no longer has an invented threshold. Apple publishes no
  limit and Apple Silicon runs at 90-100 °C under load by design, so the colour
  now follows macOS's own thermal verdict - the same way the memory row follows
  memory pressure. The degrees are still shown.
- A finished torrent says what it downloaded, how much, and whether it is still
  sharing. It used to borrow the timer's "the timer has finished". Reaching the
  give-back target now says so too.
- The keyboard lock releases the instant it is asked to, and hands focus back to
  the app that had it before the lock.
- macOS 15 and newer: the first-launch instructions in every README and on the
  site now describe the path Apple actually left - System Settings → Privacy &
  Security → Open Anyway.
- Hop can be installed with Homebrew: `brew install --cask antonyshakirov/tap/hop`.
- The archive module can be hidden from the panel without switching it off, the
  screen-selection action wears a camera glyph, and the cleaning-mode keyboard
  unlocks the moment its bar is full.

## 1.5.0 - 2026-07-26

- File archives: a new module - its row opens a window, and that window is the
  drop target; ⌘V works too, several files at once. What you add waits in a list
  until you press the button: archives are unpacked, anything else is packed
  into one archive. Results land on the Desktop by default, or next to the
  original, or in any folder you choose. zip, tar, tar.gz, tar.bz2, tar.xz and
  gz are handled natively; rar and 7z fetch a small signature-verified helper
  the first time one turns up. Hop unpacks rar but never creates it. "Open
  archives with Hop" makes Hop the opener in Finder, whether or not the module
  is visible in the panel.
- Cleaning mode: a new module - tapping 1, 5 or 15 minutes, or ∞, stops every
  key so the keyboard can be wiped without shutting the Mac down. A cover
  explains what is happening and the menu-bar icon turns into a keyboard. Four
  ways out: the cover's button, the panel's button, opening the panel, or
  holding esc + shift for five seconds. A short press of the power key is swallowed
  too; holding it still forces the Mac off, because that is hardware.
- Color eyedropper: a new module - picked colors stay as a list, each row
  carrying hex, rgb and hsl in its own column, and each of the three copies on
  click. The order never changes under the cursor. How many colors to keep and
  how many rows to show are settings. No screen-recording permission needed.
- Text recognition: a new module - frame an area of the screen, or drop a
  picture into the window and paste one with ⌘V. The text and any QR codes come
  out in a window you can read, edit and copy from, and land in the clipboard
  history at the same time.
- Documents in the converter: markdown to PDF laid out by Hop itself, Word
  files to PDF or markdown, and a PDF's text extracted as markdown - scanned
  pages are read with Vision. The markdown engine is our own, so there is still
  no third-party dependency and nothing to download.
- Permissions tab in the info window: every permission Hop can ask for, what it
  is for, its live state, and what Hop never does. The same list is in the
  README, in every language.
- All five new modules ship hidden: the what's-new card lists them with
  checkboxes, nothing appears until you tick it, and what you enable lands on
  the first tab. The archives row carries a second switch there - whether a
  double-clicked archive should open through Hop.

## 1.4.0 - 2026-07-22

- Spaces: the menu-bar icon now carries up to four tabs, and any module can be
  dragged from one tab to another. A "modules & tabs" table in settings lays it
  all out, with an inactive bucket for the modules you've set aside.
- Time tracker: a new module - a flat list of tasks, each with today's time and a
  running total. Today's time is editable by hand, and a banner appears once a
  task has been timing for over 8 hours.
- To-dos: a new checklist module; completed items sink to the bottom.
- Clipboard: copied files are now kept by name (several at once show as
  "name +N"), and pasting restores the actual file.
- Menu-bar icon: small corner badges show status at a glance - time wedges,
  no-sleep and closed-lid dots, an alert "!", torrent arrows - with a setting to
  keep them colored or monochrome.
- Converter: ⌘V paste works on every keyboard layout now, including when the
  window is opened from the background.
- Settings: a "visible rows" setting for the task and tracker lists, and a
  KB/s / MB/s toggle for torrent speed limits.
- Monitor: the memory figure now matches Activity Monitor's Memory Used exactly.
- Timer: on finish it plays a single sound, and the digits pulse until you reset.
- Support: for anyone who'd like to, a card in the info window makes it possible
  to support hop, with a Telegram link in the footer - a gift, no perks attached.

## 1.3.1 - 2026-07-18

- Torrents: enabling the module now downloads the engine right away - the
  what's-new card walks through it in two steps: an explicit enable with
  the honest ~26 MB cost, then live download progress with the follow-up
  choices (show the module when empty, make Hop the default for .torrent
  and magnet). Enabling from onboarding or settings prefetches the engine
  the same way. The download icon in a torrent row lights up only while
  bytes are actually flowing.
- Monitor: memory now matches Activity Monitor's Memory Used exactly
  (the old formula under-reported by gigabytes after days of uptime);
  disk shows decimal gigabytes like Finder; network speeds use decimal
  units like everywhere else in the app.
- Updates: leftover staging folders from past updates are swept at launch.
- What's new: releases are visually separated, and every screenshot uses
  unambiguously open content.

## 1.3.0 - 2026-07-18

- Torrents: a lite BitTorrent client built into the panel. Drop a .torrent
  file or paste a magnet link; pick individual files before and during the
  download; pause, resume and seed with an optional stop-at-ratio-1.0
  policy. The download engine is not bundled - it downloads on demand
  (~26 MB, signature-verified) the first time you enable the module, and
  talks only to the app over a local loopback port. Hop can optionally
  become the default app for .torrent files and magnet links. If a
  download's files are deleted from disk mid-download, Hop pauses the
  torrent and offers to re-download.
- Awake: keep-awake now keeps the display on by default (previously only
  the system stayed awake and the screen could still sleep); the lid
  button's one-time admin prompt actually appears now (it silently failed
  for everyone since 1.0.0), and lid mode verifies the real power state,
  re-requesting rights when the setup goes stale.
- Windows: the tiling hotkeys register at launch - they used to stay dead
  until the keep-awake hotkey was pressed once.
- Monitor: battery discharge wattage is computed correctly (some Macs
  showed absurd readings); power and battery-health icons no longer clash
  in the light theme.
- Updates: a found release now installs at the first idle moment, and the
  check runs hourly instead of every six hours.
- Internal: developer-only launch flags are compiled out of release
  builds; engine downloads require https and validate every member path
  inside a torrent.

## 1.2.0 - 2026-07-15

- Updates: the app relaunches itself after installing a release, and a
  found update also installs right after the Mac wakes from sleep. This
  fixes the broken Finder icon two live instances used to cause.
- Monitor: the memory row shows RAM and swap separately, and its color
  follows macOS's own memory-pressure signal - the manual "memory+swap %"
  threshold is gone.
- Panel: keyboard transparency - typing goes to the app underneath the
  open panel, except timer digit entry and the clipboard search field.

## 1.1.0 - 2026-07-15

- Clipboard history keeps images, with a setting for visible rows.
- Video conversion: format, resolution and compression are independent
  choices; whole-batch progress with percentage; sizes in decimal units
  matching Finder; battery health reads the calibrated figure.
- Monitor: redrawn charts with equal widths, a clearer download/upload
  pair, swap with its GB unit, chart window setting up to an hour.
- Awake: lid mode blanks the built-in panel while the lid is closed.
- Settings: module reordering is a hand-rolled drag with a live gap;
  dark and light app icon variants; opaque title bar.
- Help: a "what's new" tab, plain-language pass over every translation,
  product-page and GitHub links in the footer.
- Fixes: window raising above the frontmost app, hotkey legend covering
  every zone, light-theme contrast, theme switch repainting open windows.

## 1.0.0 - 2026-07-13

First release. Timer with a dot-matrix display, cycle templates and a
stopwatch; no-sleep (including a closed-lid mode); system monitor with swap
and thresholds; clipboard history; file converter (images, PDF, video,
audio); window manager with zones and hotkeys; speed test;
safe mode on crash loop; auto-update with an Ed25519 signature.
