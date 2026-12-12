# Automating Hop

Hop can be read and driven from outside the app — by an AI agent, a script, a
Shortcut, or by hand in a text editor. There is no API to sign up for and nothing
to install: it is two JSON files and a URL scheme.

Everything lives in

```
~/Library/Application Support/com.antonshakirov.minimo/
```

(`com.antonshakirov.minimo.dev` for the development build).

## Connecting an AI agent (MCP)

The quickest way to let an agent drive Hop is the MCP server built into
`hopctl`, the command-line tool inside the app. Open **Settings → Automation**,
pick the program your agent runs in (Claude Code, Codex, Gemini CLI, Cursor,
VS Code, Zed, Claude Desktop, LM Studio and others) and Hop shows the exact
command to run or the config block to paste, with the path to `hopctl` filled
in. For example, in Claude Code:

```
claude mcp add --scope user hop -- '/Applications/Hop.app/Contents/MacOS/hopctl' mcp
```

Hop connects to the program, not to a model: whichever model the program uses
gets the same tools. The agent can then read what Hop is doing, start and pause
timers, run the stopwatch, add, complete and delete tasks, start and stop time
tracking, convert images, and reach every other protocol-2 verb through
`hop_do`. Each call is a protocol-2 request (below), so it gets an explicit
result and the agent re-reads the state to confirm it. The server talks over
stdio only: no network listener, no account, nothing leaves the Mac. Hop has to
be running.

## Confirmed requests with explicit results (protocol 2)

Use this protocol for tasks, timers, stopwatch, time tracking and audio when the installed
`agent-state.json` lists `2` in `supportedAgentProtocols` and
`agent-capabilities.json` has `schemaVersion: 2`. Read those installed capabilities
first. They contain the exact request JSON Schema, actions and limits. The website
catalog is a reference and cannot establish what an installed build supports.

The desktop agent needs the customer's permission to read and write the directory
above, and Hop must be running. Obtain explicit approval for the exact change.
Create one immutable UTF-8 request of at most 64 KiB with a lowercase UUID, version
2, UTC `createdAt`/`expiresAt` and `confirmation` with method
`client_agent_attestation` and UTC `confirmedAt`. Approval follows creation;
execution must occur before expiry, within ten minutes of creation. Hop validates
the format and timing; the external agent obtains the actual customer's consent.

After confirmation, publish `agent-requests/<id>.json` atomically without replacing
an existing file. Use a private 0600 temporary file in the same directory, flush it,
then create the final name without replacement. Do not edit a published request.
Read `agent-results/<id>.json` and match its version, ID and SHA256 `requestDigest`
to the exact request bytes. Wait for this result before dependent actions, then
read `agent-state.json` to check current state.

Results are `applied`, `no_change`, `rejected`, `indeterminate` or `conflict`.
Applied means the current app session accepted the action; it does not add stronger
persistence guarantees to the underlying task or timer store. Retry only the same
ID with identical bytes. An uncertain outcome must be inspected with the customer;
never invent a new ID to work around it. The durable journal prevents a retry from
repeating an effect across app restarts. Terminal receipts are retained for at least
30 days; expired requests cannot execute as new operations.

Starting a timer replaces the current timer or stopwatch and clears its progress. `tracker.stop` ends **all active
tracking sessions**. Complete/delete tasks by the exact UUID from state. These
scopes must be included in the customer's approval. Other actions retain their
legacy behavior below. Emptying the legacy command file is not a per-command
success receipt, and automatic retries of that file are unsafe.

The bridge opens no network listener and does not authenticate remote identities.
It uses the same local user boundary as the existing file automation. Keep these
files private; they can contain personal tasks. The public website neither reads
nor controls a Mac. The full contract is in
[agent-protocol-v2.md](agent-protocol-v2.md). `Hop --agent-contract` exports the
reference capabilities without starting the normal menu-bar app.

## Reading what Hop is doing

`agent-state.json` is written by Hop every few seconds and after every command:

```json
{
  "version": 1,
  "timer": {
    "mode": "countdown",
    "state": "running",
    "remainingSeconds": 812,
    "durationSeconds": 960
  },
  "tracking": { "task": "design", "todaySeconds": 5400 },
  "keepAwake": false,
  "lidMode": false,
  "keyboardLocked": false,
  "todos": [
    {
      "id": "72D31DD8-A52F-466E-86B6-F5BB37D44D0F",
      "text": "call the notary",
      "done": false,
      "note": "ask for the second copy",
      "important": true,
      "remindAt": "2026-07-28T15:00:00Z",
      "repeatDays": [2, 4]
    }
  ]
}
```

It is written whole each time, never patched, so a reader never sees half a file.

## Telling Hop what to do

Write `agent-commands.json`. Hop performs the commands and then EMPTIES the file
— an empty `commands` array is the acknowledgement, so a script can wait for it.
A file it cannot use at all is left alone rather than silently discarded.

```json
{
  "commands": [
    { "do": "timer.start", "minutes": 16 },
    { "do": "todo.add", "text": "call the notary", "note": "ask for the copy",
      "remindAt": "2026-07-28T15:00", "repeatDays": ["mon", "wed"], "important": true }
  ]
}
```

### Verbs

| Verb | Fields | Effect |
|---|---|---|
| `timer.start` | `seconds` / `minutes` / `hours` / `duration` | Starts a countdown |
| `timer.pause` | — | Pauses it |
| `timer.reset` | — | Back to idle |
| `stopwatch.start` / `stopwatch.stop` | — | The stopwatch |
| `tracker.start` | `task` | Tracks time on that task, creating it if it is new |
| `tracker.stop` | — | Stops the active task and closes its run, so the time is filed and the row shows the period's total again |
| `todo.add` | `text`, `note`, `remindAt`, `repeatDays`, `important` | Adds a to-do |
| `todo.complete` | `text` | Ticks the matching to-do |
| `todo.delete` | `text` | Removes it |
| `keepawake.on` / `keepawake.off` | `minutes` (optional) | Keeps the Mac awake, for a while or until told otherwise |
| `lid.on` / `lid.off` | — | Keep working with the lid shut |
| `keyboard.lock` / `keyboard.unlock` | `minutes` (optional) | Locks the keyboard for cleaning |
| `window.snap` | `position` | Moves the frontmost window: `center`, `maximize`, `leftHalf`, `rightHalf`, `topHalf`, `bottomHalf`, `topLeft`, `topRight`, `bottomLeft`, `bottomRight`, `leftThird`, `centerThird`, `rightThird`, `leftTwoThirds`, `rightTwoThirds`, `centerHalf`, `topThird`, `bottomThird` |
| `window.center` / `window.maximize` | — | Shorthands for the two common ones |
| `speedtest.run` | — | Runs a speed test |
| `color.pick` | — | Opens the eyedropper |
| `ocr.capture` | — | Starts a screen-text selection |
| `clipboard.copy` | `text` | Puts text on the pasteboard and into the history |
| `panel.open` | — | Opens Hop's panel |

The parser is deliberately forgiving, because the thing writing the file is often
a language model:

- the verb key may be `do`, `command` or `action`;
- a bare array works as well as `{"commands": [...]}`;
- a duration may be `{"minutes": 16}`, `{"seconds": 960}`, `"16m"`, `"1h30m"`,
  `"25:00"` or a bare number, which is read as minutes;
- `repeatDays` may be numbers (1 = Sunday) or names (`mon`, `tuesday`);
- `remindAt` may be ISO-8601 or a local `2026-07-28 15:00`;
- one malformed entry never discards the rest, and an unknown verb is skipped.

## hop:// links

The same vocabulary as a URL, which is what Shortcuts can open:

```
hop://timer/start?minutes=16
hop://timer/pause
hop://todo/add?text=call%20the%20notary&important=true&repeatDays=mon,wed
hop://tracker/start?task=design
hop://awake/on?minutes=30
hop://window/snap?position=center
hop://keyboard/lock?minutes=2
hop://lid/on
```

From a terminal or a script: `open "hop://timer/start?minutes=16"`.

The test build Hop Dev answers only `hop-dev://` links (`hop-dev://lid/on`), so `hop://` always reaches the installed Hop.

### Shortcuts

Any of the links above works as a Shortcut: one action, **Open URL**, with the
link in it. Name it whatever suits you and it runs like any other shortcut.

## Editing the task list directly

`todos.json` is the to-do list, and Hop reloads it when something else changes
it. Append an item and it appears in the panel within a second:

```json
{
  "items": [
    { "id": "11111111-2222-4333-8444-555555555555",
      "text": "call the notary",
      "done": false,
      "note": "ask for the second copy",
      "important": true }
  ]
}
```

`id` must be a UUID and unique. `remindAt`, `firedAt`, `snoozedUntil` and
`doneAt` (when the item was ticked off) are
stored the way Foundation encodes a `Date` — seconds since 2001-01-01 UTC — so
`todo.add` through the command file is the easier route when a reminder is
involved.

Completed items leave `todos.json` the day after they were ticked off (a
setting can keep them) and are appended to `todos-archive.json` in the same
folder, in the same shape — read it for what has been done, and leave the
writing to Hop.

Protocol-2 clock commands respect the reported mode. Timer pause/reset reject stopwatch mode; stopwatch stop rejects countdown mode. Stopwatch start resumes a paused stopwatch, leaves a running stopwatch unchanged and rejects a running or paused countdown. The customer can approve timer.reset before switching from a paused countdown. State includes stopwatch elapsedSeconds.


## Audio through protocol 2

Read the installed capabilities before offering an audio action. Confirm the
exact device, app, source and change with the customer, then send one command.
The [audio command reference](agent-protocol-v2.md#confirmed-audio-controls)
describes master controls, output app settings and input sources.

Input start and live input edits wait for session acknowledgement. A pending
start can be cancelled by a separate confirmed `audio.inputMixer.set` request
with `enabled: false`. Stop does not erase source presets. Reading state or
saving source settings while stopped does not capture audio. After restart,
settings can remain active in the preset while runtime `running` is false.

Treat `indeterminate` as an uncertain outcome: inspect state and obtain a fresh
customer decision. Never generate a new ID solely to retry an uncertain start.
An enabled output mixer does not prove that an app is audibly playing. Device
and app discovery remains available while the Sound controls are closed.
