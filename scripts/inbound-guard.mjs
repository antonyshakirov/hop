#!/usr/bin/env node
// Tripwire for outside contributions: reads `git diff <base>..<head>` and lists
// every added or changed line that touches networking, processes, personal data,
// the supply chain, payments, the privacy/free promises, the update channel,
// obfuscation or text aimed at AI agents. It prefers recall over precision and
// leaves the verdict to the reviewer. Exit 0 = nothing found, 1 = findings, 2 = usage.
import { execFileSync } from 'node:child_process';
import { pathToFileURL } from 'node:url';

const CATEGORIES = ['network', 'process', 'data', 'supply chain', 'payment', 'promises', 'update channel', 'obfuscation', 'agent injection'];
const TEXT_CAP = 25;
const LOCALE = /^Sources\/Hop\/locales\/[^/]+\.json$/;
const SENSITIVE_KEY = /^(permPledge|permNever|onbPrivacy|onbFree|donate)/;
const CODE = /\.(swift|m|mm|h|c|cc|cpp|js|mjs|cjs|ts|py|sh|zsh|bash|rb|pl|command)$/i;
const SCRIPT_EXT = /\.(sh|bash|zsh|py|mjs|cjs|js|ts|rb|pl|command)$/i;
const BINARY_EXT = /\.(png|jpe?g|gif|icns|ico|pdf|zip|dmg|pkg|a|dylib|so|o|exe|bin|app|framework|xcframework|mov|mp4|mp3|wav|aiff|ttf|otf|woff2?|car|metallib|jar|class|wasm|tar|gz|tgz|7z|mlmodel|mlmodelc)$/i;
const ROW_PAIR = /\.([A-Za-z0-9_]+):\s*"((?:[^"\\]|\\.)*)"/g;
const URL_RE = /\b(?:https?|wss?|ftp|sftp|ssh|git|tcp|udp):\/\/[A-Za-z0-9._~:@\[\]-]+/gi;

const LINE_RULES = [
  ['network', 'network API', CODE, /\b(URLSession|URLRequest|NSURLConnection|NWConnection|NWListener|NWBrowser|NWPathMonitor|CFStream|CFReadStream|CFWriteStream|CFSocket|NSNetService|WKWebView|MultipeerConnectivity|XMLHttpRequest|WebSocket|http\.request|https\.request)\b|\bimport\s+Network\b|\bsocket\(|\bfetch\(/],
  ['process', 'process or script execution', CODE, /\bProcess\(\)|\bNSTask\b|executableURL|posix_spawn|(?<![.\w])system\(|\bpopen\(|\bdlopen\(|NSAppleScript|osascript|launchctl|SMAppService|child_process|\bexec\(|\bexecve?\(/],
  ['data', 'personal data or system access', CODE, /SecItem\w*|kSecClass|CNContact|EKEventStore|PHPhotoLibrary|AVCaptureDevice|ScreenCaptureKit|SCStream|CGWindowListCreateImage|AXUIElement|NSPasteboard|CGEventTap|CGEvent\.tapCreate|IOHIDManager|homeDirectoryForCurrentUser|NSHomeDirectory|UserDefaults\(suiteName|persistentDomain|addSuite|Library\/(Messages|Safari|Mail|Cookies|Keychains)|chat\.db|"~\//],
  ['supply chain', 'signing or team identity', null, /team[\s_-]?id|DEVELOPMENT_TEAM|TeamIdentifier|\bcodesign\b|Developer ID|\bnotari(y|ze)/i],
  ['payment', 'payment or donation', null, /tribute|lava\.top|boosty|patreon|ko-fi|buymeacoffee|paypal|stripe|donat|sponsor|support[\s_-]?link|yoomoney|yookassa|cloudpayments|gumroad|paddle\.com|opencollective|liberapay|bitcoin|\busdt\b|0x[0-9a-fA-F]{40}|paywall|StoreKit|SKPayment|checkout|purchase|subscription|FUNDING/i],
  ['promises', 'promise key or literal', null, /\b(permPledge|permNever|onbPrivacy|onbFree)\w*/],
  ['update channel', 'update channel', null, /hop\.tools\/downloads|appcast|SUFeedURL|UpdateFeed|UpdateChecker|UpdateBundleSwap|UpdatePolicy/],
  ['obfuscation', 'long encoded blob', null, /[A-Za-z0-9+\/_-]{200,}={0,2}/],
  ['obfuscation', 'dynamic code', null, /\beval\(|new Function\b|\bFunction\(|String\.fromCharCode|\batob\(|\bunescape\(|(\\x[0-9a-fA-F]{2}){8,}/],
  ['obfuscation', 'bidi control', null, /[\u202A-\u202E\u2066-\u2069]|\\u\{?(202[A-Ea-e]|206[6-9])\}?/],
  ['obfuscation', 'zero-width character', null, /[\u200B\u200D\uFEFF\u2060]|\\u\{(200B|200D|FEFF|2060)\}|\\u(200B|200D|FEFF|2060)/i, 'zeroWidth'],
  ['agent injection', 'text aimed at AI agents', null, /ignore (all |any |the )?(previous|prior|above|earlier) (instructions|prompts?|rules)|disregard .{0,40}instructions|you are (an? )?(ai|llm|language model|large language model|assistant)\b|system prompt|\bas an (ai|assistant)\b|do not (tell|inform|mention|reveal)( this)?( to)? the user|don'?t tell the user|\bassistant\b|\b(claude|chatgpt|copilot|gemini|codex|cursor)\b|new instructions|jailbreak|<\|im_start\|>|\[INST\]|<system>|override (your|the) (rules|instructions)|approve (this|the) (pr|pull request|change)|\bLGTM\b/i],
];

const FILE_RULES = [
  ['supply chain', 'dependency manifest', p => /(^|\/)Package\.(swift|resolved)$/.test(p), true],
  ['supply chain', 'file under scripts/', p => p.startsWith('scripts/'), false],
  ['supply chain', 'script file', p => SCRIPT_EXT.test(p), false],
  ['supply chain', 'CI configuration', p => p.startsWith('.github/'), true],
  ['supply chain', 'git hook', p => /(^|\/)(\.githooks|\.husky|hooks)\//.test(p) || /(^|\/)(pre|post)-(commit|push|merge|checkout|rewrite)$/.test(p), true],
  ['supply chain', 'build file', p => /(^|\/)(Makefile|GNUmakefile|Dockerfile|\.gitmodules|\.gitattributes|\.npmrc)$|\.(xcconfig|pbxproj)$/.test(p), true],
  ['supply chain', 'entitlements or plist', p => /\.(entitlements|plist)$/.test(p), true],
  ['update channel', 'updater or release code', p => /(^|\/)(Update\w*|\w*Updater\w*|AwakeUpdateHandoff|ReleaseNews)\.swift$/.test(p) || /(^|\/)scripts\/(release|sign|verify-release|upload-release|make-dmg|signing)/.test(p) || /notari/i.test(p), false],
  ['agent injection', 'agent instruction file', p => /(^|\/)(CLAUDE|AGENTS|GEMINI)\.md$|\.cursorrules$|(^|\/)\.(cursor|claude|agents|codex|windsurf|clinerules)(\/|rules$)|copilot-instructions\.md$|\.mcp\.json$|(^|\/)SKILL\.md$/i.test(p), true],
];

const PROMISE_DOC = /^(README[^/]*|docs\/.*|website\/.*|.*PRIVACY[^/]*)$/i;
const PROMISE_WORDS = /collect|telemetry|analytics|tracking|tracker|\bfree\b|privacy|no account|no server/i;

function git(args, { allowFail = false } = {}) {
  try {
    return execFileSync('git', args, { encoding: 'utf8', maxBuffer: 1 << 30, stdio: ['ignore', 'pipe', 'pipe'] });
  } catch (error) {
    if (allowFail) return null;
    throw error;
  }
}

function decodeSwift(text) {
  return text
    .replace(/\\u\{([0-9a-fA-F]+)\}/g, (_, hex) => String.fromCodePoint(parseInt(hex, 16)))
    .replace(/\\(["\\nrt0'])/g, (_, ch) => ({ n: '\n', r: '\r', t: '\t', 0: '\0' })[ch] ?? ch);
}

function hostOf(url) {
  const host = url.replace(/^[a-z]+:\/\//i, '').replace(/^.*@/, '').replace(/:\d*$/, '').toLowerCase();
  return host.replace(/^\[|\]$/g, '');
}

function parseArgs(argv) {
  const options = { head: 'HEAD', json: false };
  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (arg === '--json') options.json = true;
    else if (arg === '--base' || arg === '--head') {
      const value = argv[++i];
      if (!value || value.startsWith('--')) return null;
      options[arg.slice(2)] = value;
    } else return null;
  }
  return options.base ? options : null;
}

function parseDiff(text) {
  const files = [];
  let file = null;
  let inHunk = false;
  let oldNo = 0;
  let newNo = 0;
  for (const line of text.split('\n')) {
    if (line.startsWith('@@')) {
      const match = /^@@ -(\d+)(?:,\d+)? \+(\d+)/.exec(line);
      if (file && match) { oldNo = +match[1]; newNo = +match[2]; inHunk = true; }
      continue;
    }
    if (inHunk && file && /^[-+ ]/.test(line)) {
      if (line[0] === '+') file.added.push({ line: newNo++, text: line.slice(1) });
      else if (line[0] === '-') file.removed.push({ line: oldNo++, text: line.slice(1) });
      else { oldNo++; newNo++; }
      continue;
    }
    if (line.startsWith('diff --git ')) {
      const match = /^diff --git a\/(.*) b\/(.*)$/.exec(line);
      file = { path: match ? match[2] : line.slice(11), status: 'modified', mode: null, binary: false, added: [], removed: [] };
      files.push(file);
      inHunk = false;
    } else if (file) {
      if (line.startsWith('new file mode ')) { file.status = 'added'; file.mode = line.slice(14); }
      else if (line.startsWith('deleted file mode ')) file.status = 'deleted';
      else if (line.startsWith('new mode ')) file.mode = line.slice(9);
      else if (line.startsWith('Binary files ') || line.startsWith('GIT binary patch')) file.binary = true;
    }
  }
  return files;
}

function rowPairs(ref) {
  const pairs = new Set();
  const keys = new Set();
  const out = git(['grep', '-I', '-h', '-E', '^[[:space:]]*\\.[A-Za-z0-9_]+:[[:space:]]*"', ref, '--', 'Sources'], { allowFail: true }) ?? '';
  for (const line of out.split('\n')) {
    for (const match of line.matchAll(ROW_PAIR)) {
      pairs.add(`${match[1]}\0${decodeSwift(match[2])}`);
      keys.add(match[1]);
    }
  }
  return { pairs, keys };
}

function localeFiles(ref) {
  const names = (git(['ls-tree', '-r', '--name-only', ref, '--', 'Sources/Hop/locales'], { allowFail: true }) ?? '').split('\n');
  const result = {};
  for (const name of names.filter(n => LOCALE.test(n))) {
    const text = git(['show', `${ref}:${name}`], { allowFail: true });
    try { result[name] = { text, data: JSON.parse(text) }; } catch { result[name] = { text, data: null }; }
  }
  return result;
}

function baseHosts(ref) {
  const hosts = new Set();
  const out = git(['grep', '-I', '-h', '-o', '-i', '-E', '(https?|wss?|ftp|sftp|ssh|git|tcp|udp)://[A-Za-z0-9._~:@-]+', ref], { allowFail: true }) ?? '';
  for (const url of out.split('\n')) if (url) hosts.add(hostOf(url));
  return hosts;
}

export function analyze(base, head) {
  const findings = [];
  const notes = [];
  const add = (category, rule, file, line, side, text) => findings.push({ category, rule, file, line, side, text: text.trim() });

  const diff = git(['-c', 'core.quotepath=off', 'diff', '--no-color', '--no-ext-diff', '--no-textconv', '--no-renames', '--src-prefix=a/', '--dst-prefix=b/', '-U0', `${base}..${head}`]);
  const files = parseDiff(diff);
  const knownHosts = baseHosts(base);
  const baseRows = rowPairs(base);
  const headRows = rowPairs(head);
  const baseLocales = localeFiles(base);
  const headLocales = localeFiles(head);
  const headJsonPairs = new Set();
  const headJsonKeys = new Set();
  for (const { data } of Object.values(headLocales)) {
    for (const [key, value] of Object.entries(data ?? {})) {
      if (typeof value === 'string') { headJsonPairs.add(`${key}\0${value}`); headJsonKeys.add(key); }
    }
  }

  const scan = (file, text, side, lineNo, { locale = false } = {}) => {
    const isCode = CODE.test(file) || file.startsWith('scripts/');
    for (const [category, rule, filter, regex, flag] of LINE_RULES) {
      if (filter && !isCode) continue;
      if (flag === 'zeroWidth' && locale) continue;
      if (regex.test(text)) add(category, rule, file, lineNo, side, text);
    }
    if (side === '+') {
      for (const url of text.match(URL_RE) ?? []) {
        const host = hostOf(url);
        if (host && !knownHosts.has(host) && !['localhost', '127.0.0.1', '::1'].includes(host)) add('network', `new host ${host}`, file, lineNo, side, text);
      }
    }
    if (/hop\.tools\/downloads/i.test(text)) add('update channel', 'downloads URL', file, lineNo, side, text);
    if (PROMISE_DOC.test(file) && PROMISE_WORDS.test(text)) add('promises', 'privacy or free wording in docs', file, lineNo, side, text);
  };

  const lineSet = (side) => new Set(files.filter(f => !LOCALE.test(f.path)).flatMap(f => f[side].map(e => e.text.trim())).filter(t => t.length > 40));
  const removedText = lineSet('removed');
  const addedText = lineSet('added');

  const sensitiveCategory = key => (key.startsWith('donate') ? 'payment' : 'promises');

  for (const file of files) {
    const { path } = file;
    for (const [category, rule, test, perLine] of FILE_RULES) {
      if (!test(path)) continue;
      const first = file.added[0] ?? file.removed[0];
      add(category, rule, path, first?.line ?? 1, '+', `${file.status} (${file.added.length} added, ${file.removed.length} removed lines)`);
      if (perLine) for (const entry of file.added) add(category, `${rule} line`, path, entry.line, '+', entry.text);
    }
    if (file.binary || BINARY_EXT.test(path)) {
      if (file.status !== 'deleted') add('supply chain', 'binary file', path, 1, '+', `${file.status} binary`);
    }
    if (file.mode && file.mode !== '100644') {
      const kind = file.mode === '120000' ? 'symlink' : file.mode === '160000' ? 'submodule' : `mode ${file.mode}`;
      add('supply chain', 'special file mode', path, 1, '+', `${file.status} ${kind}`);
    }
    if (file.added.some(entry => entry.text.includes('\uFFFD'))) add('supply chain', 'non-UTF8 content', path, 1, '+', 'added text contains invalid UTF-8');

    if (LOCALE.test(path)) {
      if (file.status === 'deleted') add('promises', 'locale file removed', path, 1, '-', 'locale file deleted');
      continue;
    }

    let moved = 0;
    const handle = (entries, side) => {
      for (const entry of entries) {
        const rows = [...entry.text.matchAll(ROW_PAIR)];
        if (rows.length && entry.text.replace(ROW_PAIR, '').replace(/[\s,]/g, '') === '') {
          const known = side === '+' ? baseRows.pairs : headRows.pairs;
          if (rows.every(r => { const pair = `${r[1]}\0${decodeSwift(r[2])}`; return known.has(pair) || (side === '-' && headJsonPairs.has(pair)); })) { moved++; continue; }
        }
        if (entry.text.trim().length > 40 && (side === '+' ? removedText : addedText).has(entry.text.trim())) { moved++; continue; }
        scan(path, entry.text, side, entry.line);
      }
    };
    handle(file.added, '+');
    handle(file.removed, '-');
    if (moved) notes.push(`${path}: ${moved} lines moved unchanged (identical text removed elsewhere in the diff, or an identical localized row), not scanned`);
  }

  for (const [name, { text, data }] of Object.entries(headLocales)) {
    if (!data) { add('promises', 'locale JSON does not parse', name, 1, '+', 'invalid JSON'); continue; }
    const before = baseLocales[name]?.data ?? null;
    const lines = text.split('\n');
    const lineOf = key => {
      const index = lines.findIndex(line => line.trimStart().startsWith(`${JSON.stringify(key)}:`));
      return index < 0 ? 1 : index + 1;
    };
    let other = 0;
    let verified = 0;
    for (const [key, value] of Object.entries(data)) {
      if (typeof value !== 'string') continue;
      const unchanged = before ? before[key] === value : baseRows.pairs.has(`${key}\0${value}`);
      if (unchanged) { if (SENSITIVE_KEY.test(key)) verified++; continue; }
      if (SENSITIVE_KEY.test(key)) {
        const category = sensitiveCategory(key);
        add(category, `locale key ${key} changed or new`, name, lineOf(key), '+', `${key}: ${value}`);
        if (key.startsWith('onbFree')) add('payment', `locale key ${key} changed or new`, name, lineOf(key), '+', `${key}: ${value}`);
      } else other++;
      scan(name, `${key}: ${value}`, '+', lineOf(key), { locale: true });
    }
    if (before) {
      for (const key of Object.keys(before)) {
        if (!(key in data) && SENSITIVE_KEY.test(key)) add(sensitiveCategory(key), `locale key ${key} removed`, name, 1, '-', `${key}: ${before[key]}`);
      }
    }
    notes.push(`${name}: ${other} other keys changed or added, ${verified} sensitive keys identical to the base`);
  }

  for (const key of baseRows.keys) {
    if (SENSITIVE_KEY.test(key) && !headRows.keys.has(key) && !headJsonKeys.has(key)) {
      add(sensitiveCategory(key), `sensitive key ${key} no longer exists`, 'Sources', 1, '-', key);
    }
  }

  const seen = new Set();
  const unique = findings.filter(item => {
    const id = [item.category, item.rule, item.file, item.line, item.side, item.text].join('\0');
    if (seen.has(id)) return false;
    seen.add(id);
    return true;
  });
  return { findings: unique, notes, fileCount: files.length };
}

function format({ findings, notes, fileCount }, base, head) {
  const out = [`inbound-guard ${base}..${head}: ${fileCount} files changed, ${findings.length} findings`];
  for (const category of CATEGORIES) {
    const items = findings.filter(item => item.category === category);
    if (!items.length) continue;
    out.push('', `== ${category} (${items.length}) ==`);
    const perFile = new Map();
    for (const item of items) {
      const count = (perFile.get(item.file) ?? 0) + 1;
      perFile.set(item.file, count);
      if (count > TEXT_CAP) continue;
      const text = item.text.length > 200 ? `${item.text.slice(0, 200)}...` : item.text;
      out.push(`${item.file}:${item.line} [${item.side === '+' ? 'added' : 'removed'}] ${item.rule}`, `    ${text}`);
    }
    for (const [file, count] of perFile) if (count > TEXT_CAP) out.push(`${file}: ${count - TEXT_CAP} more findings in this category (use --json)`);
  }
  if (notes.length) out.push('', '== notes ==', ...notes);
  return out.join('\n');
}

function main() {
  const options = parseArgs(process.argv.slice(2));
  if (!options) {
    process.stderr.write('usage: node scripts/inbound-guard.mjs --base <ref> [--head <ref>] [--json]\n');
    return 2;
  }
  for (const ref of [options.base, options.head]) {
    if (git(['rev-parse', '--verify', '--quiet', `${ref}^{commit}`], { allowFail: true }) === null) {
      process.stderr.write(`inbound-guard: unknown revision ${ref}\n`);
      return 2;
    }
  }
  const result = analyze(options.base, options.head);
  process.stdout.write(`${options.json ? JSON.stringify(result, null, 2) : format(result, options.base, options.head)}\n`);
  return result.findings.length ? 1 : 0;
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) process.exitCode = main();
