import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';

const locales = ['zh-CN', 'zh-TW', 'en-US', 'ja-JP'];
const write = process.argv[2] === '--write';
if (process.argv.length !== (write ? 3 : 2)) throw new Error('Usage: node check.mjs [--write]');

function catalog(locale) {
  const source = new TextDecoder('utf-8', { fatal: true }).decode(
    readFileSync(new URL(`locales/${locale}.json`, import.meta.url)),
  );
  const root = JSON.parse(source);
  const stack = [];
  for (const [token] of source.matchAll(/"(?:\\.|[^"\\])*"\s*:?|[{}]/g)) {
    if (token === '{') stack.push(new Set());
    else if (token === '}') stack.pop();
    else if (token.endsWith(':')) {
      const key = JSON.parse(token.slice(0, -1));
      if (stack.at(-1).has(key)) throw new Error(`${locale}: duplicate key ${key}`);
      stack.at(-1).add(key);
    }
  }

  const flat = new Map();
  function visit(value, path) {
    if (typeof value === 'string' && path) {
      if (!value.trim() || !value.isWellFormed()) throw new Error(`${locale}: invalid message ${path}`);
      flat.set(path, value);
      return;
    }
    if (!value || typeof value !== 'object' || Array.isArray(value) || !Object.keys(value).length) {
      throw new Error(`${locale}: invalid group ${path}`);
    }
    for (const [key, child] of Object.entries(value)) {
      if (!key.trim() || key.includes('.') || !key.isWellFormed()) throw new Error(`${locale}: invalid key ${key}`);
      visit(child, path ? `${path}.${key}` : key);
    }
  }
  visit(root, '');
  return flat;
}

function placeholders(message, label) {
  const names = [];
  const rest = message.replace(/\{([a-zA-Z_]\w*)\}/g, (_, name) => {
    names.push(name);
    return '';
  });
  if (/[{}]/.test(rest)) throw new Error(`${label}: invalid placeholder`);
  return names.sort().join(',');
}

const catalogs = locales.map(catalog);
const keys = [...catalogs[0].keys()].sort();
for (const [i, messages] of catalogs.entries()) {
  for (const key of new Set([...keys, ...messages.keys()])) {
    const label = `${locales[i]}: ${key}`;
    if (!messages.has(key)) throw new Error(`${label} missing`);
    if (!catalogs[0].has(key)) throw new Error(`${label} unexpected`);
    if (placeholders(messages.get(key), label) !== placeholders(catalogs[0].get(key), key)) {
      throw new Error(`${label} placeholder mismatch`);
    }
  }
}

function quote(text, dart) {
  const escaped = text.replace(/["\\$\p{Cc}\u2028\u2029]/gu, char => {
    if (char === '$') return dart ? '\\$' : '$';
    if (char === '"' || char === '\\') return `\\${char}`;
    return `\\u{${char.codePointAt(0).toString(16)}}`;
  });
  return `"${escaped}"`;
}

const rust = [
  '#[rustfmt::skip]',
  "pub(crate) fn lookup(locale: &str, key: &str) -> Option<&'static str> {",
  '    match locale {',
];
const dart = ['const messages = <String, Map<String, String>>{'];
for (const [i, locale] of locales.entries()) {
  rust.push(`        "${locale}" => match key {`);
  dart.push(`  "${locale}": {`);
  for (const key of keys) {
    const value = catalogs[i].get(key);
    rust.push(`            ${quote(key, false)} => Some(${quote(value, false)}),`);
    const prefix = `    ${quote(key, true)}:`;
    const literal = `${quote(value, true)},`;
    const split = prefix.length + 1 + literal.length > 80 && 8 + literal.length <= 80;
    dart.push(`${prefix}${split ? '\n        ' : ' '}${literal}`);
  }
  rust.push('            _ => None,', '        },');
  dart.push('  },');
}
rust.push('        _ => None,', '    }', '}', '');
dart.push('};', '');

for (const [path, lines] of [['src/messages.rs', rust], ['lib/src/messages.dart', dart]]) {
  const file = new URL(path, import.meta.url);
  const content = lines.join('\n');
  if (write) {
    mkdirSync(new URL('.', file), { recursive: true });
    writeFileSync(file, content);
  } else if (readFileSync(file, 'utf8') !== content) {
    throw new Error(`${path} is stale. Run node packages/i18n/check.mjs --write`);
  }
}
