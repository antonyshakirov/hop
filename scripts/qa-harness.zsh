#!/bin/zsh
# qa-harness.zsh — one artifact folder per run: boots the dev build, drives
# it through the qa verbs, captures the panel per scenario, and leaves
# everything timestamped under qa-runs/. A dev-machine tool by design:
# check-release stays the correctness gate, this produces interaction
# evidence. SPEC: docs/spec.md — "QA harness".
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
APP="${QA_APP:-$HOME/Applications/Hop.app}"
HOPCTL="$(cd "$REPO" && swift build --show-bin-path 2>/dev/null)/hopctl"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="$REPO/qa-runs/$STAMP"
mkdir -p "$OUT"

echo "run: $OUT"

# Isolated storage comes free: the dev bundle id already owns a separate
# Application Support directory, so no scenario touches real user data.

run_qa() {
    # run_qa <label> <verb-args...> — one request, result into the artifacts.
    local label="$1"; shift
    if "$HOPCTL" --dev --timeout 15 qa "$@" > "$OUT/$label.json" 2>&1; then
        echo "  ok: $label"
    else
        echo "  fail($?): $label — see $OUT/$label.json"
    fi
}

# The app must be running with a visible panel for capture; open it first.
open "$APP" 2>/dev/null || true
sleep 4

run_qa state-initial state

# Scenario: open the panel, capture it, press a timer preset, capture again,
# re-read state for the verification half.
run_qa open open
sleep 1
run_qa capture-panel capture "$OUT/panel.png"
run_qa press-preset press timer.preset.25
run_qa capture-timer capture "$OUT/panel-timer.png"
run_qa state-final state

# A drag through the same mutations the gesture recognizer commits:
# timer into tab 0 position 0 is a no-op-shaped but fully exercised round trip.
run_qa drag-timer drag timer 0 0
run_qa state-after-drag state

echo "artifacts: $OUT"
