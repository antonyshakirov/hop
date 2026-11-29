#!/bin/zsh
# Removes Hop Dev.app together with everything it installed. Hop.app is never touched.
# SPEC: docs/spec.md — "Parallel dev build", removing Hop Dev.
#
#   ./scripts/remove-dev.sh                 — remove Hop Dev now; macOS asks for the administrator
#                                             password when its network filter is installed
#   ./scripts/remove-dev.sh --no-password   — remove everything that needs no password; an installed
#                                             network filter stays, with the app that can remove it
#   ./scripts/remove-dev.sh --if-idle       — remove it only when it is not running and
#                                             has not run for HOP_DEV_IDLE_HOURS (24); no password
#   ./scripts/remove-dev.sh --install-agent — keep a launchd agent that runs --if-idle hourly
set -euo pipefail

SELF="${0:A}"
ID="com.antonshakirov.minimo.dev"
APP="${HOP_DEV_APP:-/Applications/Hop Dev.app}"
IDLE_HOURS="${HOP_DEV_IDLE_HOURS:-24}"
STAMP="$HOME/Library/Application Support/$ID/last-launch"
AGENT_LABEL="$ID.cleanup"
AGENT_PLIST="$HOME/Library/LaunchAgents/$AGENT_LABEL.plist"
AGENT_HOME="$HOME/Library/Application Support/Hop Dev Cleanup"
KEPT="$AGENT_HOME/filter-kept"
FAILED="$AGENT_HOME/last-failure"
LOCK="$AGENT_HOME/lock"
MODE="${1:-now}"
# Tests run the app binary directly and leave launchd and the privacy database alone.
TEST="${HOP_DEV_TEST:-}"

say() { print -r -- "remove-dev: $*"; }

install_agent() {
    mkdir -p "$AGENT_HOME" "${AGENT_PLIST:h}" "$HOME/Library/Logs"
    if [[ "$SELF" != "$AGENT_HOME/remove-dev.sh" ]]; then
        cp "$SELF" "$AGENT_HOME/remove-dev.sh.new" && mv "$AGENT_HOME/remove-dev.sh.new" "$AGENT_HOME/remove-dev.sh"
    fi
    local wanted="$AGENT_HOME/agent.plist"
    /usr/bin/python3 - "$wanted" "$AGENT_LABEL" "$AGENT_HOME/remove-dev.sh" "$HOME/Library/Logs/Hop Dev Cleanup.log" <<'PY'
import plistlib, sys
path, label, script, log = sys.argv[1:]
plistlib.dump({"Label": label, "ProgramArguments": ["/bin/zsh", script, "--if-idle"],
               "StartInterval": 3600, "RunAtLoad": True, "ProcessType": "Background",
               "StandardOutPath": log, "StandardErrorPath": log}, open(path, "wb"))
PY
    # The plist is rewritten only when it changes: every new agent file shows a background-item notice.
    if ! cmp -s "$wanted" "$AGENT_PLIST"; then
        [[ -n "$TEST" ]] || launchctl bootout "gui/$UID/$AGENT_LABEL" 2>/dev/null || true
        mv "$wanted" "$AGENT_PLIST"
    else
        rm -f "$wanted"
    fi
    [[ -n "$TEST" ]] || launchctl print "gui/$UID/$AGENT_LABEL" >/dev/null 2>&1 \
        || launchctl bootstrap "gui/$UID" "$AGENT_PLIST"
    say "agent: $AGENT_PLIST"
}

[[ "$MODE" == "--install-agent" ]] && { install_agent; exit 0; }
[[ "$MODE" == "now" || "$MODE" == "--if-idle" || "$MODE" == "--no-password" ]] || { say "unknown option $MODE"; exit 2; }

[[ "${APP:t}" == "Hop Dev.app" ]] || { say "refusing $APP: only Hop Dev.app is removed"; exit 1; }
[[ -d "$APP" ]] || { say "nothing to remove"; exit 0; }
[[ "$(plutil -extract CFBundleIdentifier raw "$APP/Contents/Info.plist" 2>/dev/null || true)" == "$ID" ]] \
    || { say "refusing $APP: its bundle id is not $ID"; exit 1; }

# Both apps run a binary named Hop: a process counts only by this bundle's exact executable path.
pids() {
    local pid executable
    ps -axo pid=,comm= | while read -r pid executable; do
        [[ "$executable" == "$APP/Contents/MacOS/Hop" ]] && print -r -- "$pid"
    done
    return 0
}
running() { [[ -n "$(pids)" ]]; }

mkdir -p "$AGENT_HOME"
[[ -n "$(find "$LOCK" -maxdepth 0 -mmin +15 2>/dev/null)" ]] && rmdir "$LOCK" 2>/dev/null
mkdir "$LOCK" 2>/dev/null || { say "another removal is running"; [[ "$MODE" == "--if-idle" ]] && exit 0; exit 1; }
LOG="$(mktemp -t hop-remove-dev)"
trap 'rm -f "$LOG"; rmdir "$LOCK" 2>/dev/null' EXIT

if [[ "$MODE" == "--if-idle" ]]; then
    if running; then
        mkdir -p "${STAMP:h}" && touch "$STAMP"
        exit 0
    fi
    last="$(stat -f %m "$APP")"
    [[ -f "$STAMP" ]] && (( $(stat -f %m "$STAMP") > last )) && last="$(stat -f %m "$STAMP")"
    (( $(date +%s) - last < IDLE_HOURS * 3600 )) && exit 0
    # Already reduced to the filter: nothing more can go without the password.
    [[ -f "$KEPT" && "$KEPT" -nt "$APP" && ! "$STAMP" -nt "$KEPT" ]] && exit 0
    [[ -f "$FAILED" ]] && (( $(date +%s) - $(stat -f %m "$FAILED") < 24 * 3600 )) && exit 0
    say "idle for ${IDLE_HOURS}h, removing"
fi

if [[ "$(plutil -extract HopDevRemovalVersion raw "$APP/Contents/Info.plist" 2>/dev/null || true)" != "1" ]]; then
    say "this Hop Dev predates the removal mode; install a fresh dev build over it, then run this again"
    exit 1
fi

for pid in $(pids); do kill "$pid" 2>/dev/null || true; done
for _ in {1..20}; do running || break; sleep 0.5; done

FLAGS=(--remove-dev)
[[ "$MODE" == "now" ]] || FLAGS+=(--no-password)
if [[ -n "$TEST" ]]; then
    "$APP/Contents/MacOS/Hop" "${FLAGS[@]}" >"$LOG" 2>&1 || true
else
    # Through LaunchServices Hop Dev acts on its own behalf: its own containers, extension and bundle.
    /usr/bin/open -W -n -g --stdout "$LOG" --stderr "$LOG" "$APP" --args "${FLAGS[@]}" || true
fi
grep '^remove-dev: ' "$LOG" || true

if grep -qx 'remove-dev: done: filter kept' "$LOG"; then
    [[ -n "$TEST" ]] || tccutil reset All "$ID" >/dev/null 2>&1 || true
    touch "$KEPT"; rm -f "$FAILED"
    say "the network filter needs the administrator password: run $SELF"
    exit 0
fi
if ! grep -qx 'remove-dev: done: ok' "$LOG"; then
    touch "$FAILED"
    say "Hop Dev is kept so the removal can be retried"
    exit 1
fi
[[ -n "$TEST" ]] || tccutil reset All "$ID" >/dev/null 2>&1 || true
[[ ! -e "$APP" ]] || { say "$APP is still there"; exit 1; }
rm -f "$KEPT" "$FAILED"
# Only by hand: an unattended job touching a container can raise a request to access other apps' data.
CONTAINER="$HOME/Library/Containers/$ID.plugin-runtime"
if [[ "$MODE" == "now" && -d "$CONTAINER" ]]; then
    rm -rf "$CONTAINER" 2>/dev/null || true
fi
[[ "$MODE" == "now" && ! -d "$CONTAINER" ]] || say "may be left: the empty container $CONTAINER"
say "Hop Dev removed"
