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
#    on PATH and a provider configured outside the repo.
if command -v intl-ai >/dev/null 2>&1; then
    intl-ai fill --config intl-ai.toml
else
    echo "⚠ intl-ai not installed — skipping fill (source check passed)"
fi
