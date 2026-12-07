#!/usr/bin/env python3
"""Rewrite Sources/Hop/locales/*.json in the repo's canonical style.

`intl-ai fill` emits canonical 2-space JSON; the locale files are kept at
1-space indent, sorted keys, unescaped non-ASCII (see
scripts/l10n-migrate/extract.py, which writes them the same way). Running
this after a fill keeps the diff to the keys that actually changed instead
of reindenting twenty files. Exits 1 if a file is not a flat string map —
a nested object would not decode in L10n.jsonTable.
"""
import json
import sys
from pathlib import Path

LOCALES = Path("Sources/Hop/locales")

changed = 0
for path in sorted(LOCALES.glob("*.json")):
    data = json.loads(path.read_text(encoding="utf-8"))
    if not all(isinstance(v, str) for v in data.values()):
        sys.exit(f"{path}: not a flat string map — refusing to rewrite")
    canonical = json.dumps(data, ensure_ascii=False, indent=1,
                           sort_keys=True)
    if path.read_text(encoding="utf-8") != canonical:
        path.write_text(canonical, encoding="utf-8")
        changed += 1

print(f"reformatted {changed} file(s)")
