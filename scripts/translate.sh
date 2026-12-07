#!/bin/zsh
# translate.sh — the copy pipeline: slop-check the English source first,
# then fill the unmaintained locales. A translation of slop is slop in
# twenty-two languages, so the source gate runs before fill, always.
set -euo pipefail
cd "$(dirname "$0")/.."

# 1. The slop gate: English source strings are checked for AI-writing tells
#    before anything downstream consumes them.
./scripts/check-copy-slop.sh

# 2. Fill: machine-translate the locales nobody maintains. Requires intl-ai
#    on PATH and a provider configured outside the repo — .env (gitignored)
#    carries INTL_AI_MODEL / INTL_AI_API_KEY / INTL_AI_BASE_URL for any
#    OpenAI-compatible endpoint; see .env.example.
if command -v intl-ai >/dev/null 2>&1; then
    if [[ -f .env ]]; then
        set -a
        source .env
        set +a
    fi
    intl-ai fill --config intl-ai.fill.toml
    # intl-ai writes canonical 2-space JSON; the locale files are 1-space,
    # sorted, unescaped — restore that so the diff is only the new keys.
    python3 scripts/l10n-format.py
else
    echo "⚠ intl-ai not installed — skipping fill (source check passed)"
fi
