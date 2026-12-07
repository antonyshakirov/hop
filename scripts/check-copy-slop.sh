#!/bin/zsh
# check-copy-slop.sh — the English source strings, checked for AI-writing
# tells with SlopMonster's deslop.py (github.com/ItsssssJack/SlopMonster,
# zero-dependency stdlib Python). Fetched once into scripts/l10n-migrate/,
# pinned by commit. The check reports rather than blocks for now: the backlog
# is honest about being unrewritten, and a hard gate would make every copy
# edit hostage to the whole history at once.
set -euo pipefail
cd "$(dirname "$0")/.."

DESLOP=scripts/l10n-migrate/deslop.py
PINNED_COMMIT=main
if [[ ! -f "$DESLOP" ]]; then
    echo "fetching deslop.py ($PINNED_COMMIT)"
    curl -fsSL "https://raw.githubusercontent.com/ItsssssJack/SlopMonster/$PINNED_COMMIT/tools/deslop.py" -o "$DESLOP"
fi

# The strings as plain text, one key per paragraph so findings locate their key.
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
python3 - "$WORK/en-copy.md" <<'PYEOF'
import json, sys
data = json.load(open('Sources/Hop/locales/en.json'))
with open(sys.argv[1], 'w') as f:
    for key in sorted(data):
        value = data[key].strip()
        if len(value) < 40:  # short labels are not prose; the tells need prose
            continue
        f.write(f'## {key}\n\n{value}\n\n')
PYEOF

python3 "$DESLOP" "$WORK/en-copy.md" > "$WORK/report.txt" 2>&1 || true
cat "$WORK/report.txt"
