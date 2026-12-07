#!/usr/bin/env python3
"""Extract per-language entries from L10n.swift tables into locales/<lang>.json.

A real scanner, not line-based regexes: several entries ride on one line, and
values are either string literals or computed expressions (PluginCopy.text,
HangingWords.glued, ...). Literals go to JSON; computed expressions go to
overlays.json so the rewrite can emit them back into Swift. Any byte of a
table block that is neither entry, whitespace, comma nor comment is an error
— a silent drop here is a lost translation in the app.
"""
import re, json, sys, os

SRC = 'Sources/Hop/L10n.swift'
OUT = 'Sources/Hop/locales'

s = open(SRC).read()

tables = {}
for m in re.finditer(r'private static let (\w+)Table: \[L10nKey: String\] = \[', s):
    lang = m.group(1)
    start = m.end()
    # the block ends at the first closing bracket starting a line
    endm = re.search(r'\n\s*\]\s*\n', s[start:])
    tables[lang] = s[start:start + endm.start()]

def decode_swift_string(body):
    """body is the inside of a "..." literal (quotes already stripped)."""
    out = []
    i = 0
    while i < len(body):
        c = body[i]
        if c != '\\':
            out.append(c); i += 1; continue
        nxt = body[i+1]
        if nxt == 'n': out.append('\n'); i += 2
        elif nxt == 't': out.append('\t'); i += 2
        elif nxt == '"': out.append('"'); i += 2
        elif nxt == '\\': out.append('\\'); i += 2
        elif nxt == 'u':
            j = body.index('}', i)
            out.append(chr(int(body[i+3:j], 16))); i = j + 1
        elif nxt == '0': out.append('\0'); i += 2
        else:
            raise ValueError(f'unknown escape \\{nxt}')
    return ''.join(out)

def scan(block, lang):
    """Walk the block yielding (key, kind, value). Errors raise."""
    i = 0
    n = len(block)
    while i < n:
        c = block[i]
        if c in ' \t\n,':
            i += 1; continue
        if block.startswith('//', i):
            i = block.index('\n', i) if '\n' in block[i:] else n
            continue
        if c != '.':
            raise ValueError(f'{lang}: unexpected char {c!r} at {i}: {block[i:i+80]!r}')
        m = re.match(r'\.(\w+)\s*:\s*', block[i:])
        if not m:
            raise ValueError(f'{lang}: bad entry head at {i}: {block[i:i+80]!r}')
        key = m.group(1)
        i += m.end()
        # value: string literal or balanced expression up to top-level comma or end
        if block[i] == '"':
            # scan string literal
            j = i + 1
            while j < n:
                if block[j] == '\\': j += 2; continue
                if block[j] == '"': break
                j += 1
            body = block[i+1:j]
            yield (key, 'literal', decode_swift_string(body))
            i = j + 1
        else:
            # expression: scan to top-level comma or end of block, tracking parens
            depth = 0
            j = i
            instr = False
            while j < n:
                ch = block[j]
                if instr:
                    if ch == '\\': j += 2; continue
                    if ch == '"': instr = False
                    j += 1; continue
                if ch == '"': instr = True; j += 1; continue
                if ch in '([': depth += 1
                elif ch in ')]': depth -= 1
                elif ch == ',' and depth == 0: break
                elif ch == '.' and depth == 0 and re.match(r'\.\w+\s*:', block[j:]):
                    break  # next entry without comma (shouldn't happen, but)
                j += 1
            expr = block[i:j].strip()
            if not expr:
                raise ValueError(f'{lang}: empty expression for {key}')
            yield (key, 'computed', expr)
            i = j

os.makedirs(OUT, exist_ok=True)
all_overlays = {}
errors = []
for lang, block in sorted(tables.items()):
    data, overlay = {}, {}
    try:
        for key, kind, value in scan(block, lang):
            if kind == 'literal':
                data[key] = value
            else:
                overlay[key] = value
    except ValueError as e:
        errors.append(str(e))
    with open(f'{OUT}/{lang}.json', 'w') as f:
        json.dump(data, f, ensure_ascii=False, indent=1, sort_keys=True)
    all_overlays[lang] = overlay
    print(f'{lang}: {len(data)} literal, {len(overlay)} computed')

with open('scripts/l10n-migrate/overlays.json', 'w') as f:
    json.dump(all_overlays, f, ensure_ascii=False, indent=1, sort_keys=True)
print('errors:', len(errors))
for e in errors[:8]: print(' ', e)
sys.exit(1 if errors else 0)
