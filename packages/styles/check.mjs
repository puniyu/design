import { readFileSync } from 'node:fs'

const read = path => readFileSync(new URL(path, import.meta.url), 'utf8').replace(/\s+/g, ' ')
const name = key => key.replace(/([a-z])([A-Z])/g, '$1-$2').toLowerCase().replaceAll('_', '-').replace(/^xl(\d)$/, '$1xl')
const rust = group => entries(read(`src/${group}.rs`), /pub const (\w+): [^=]+ = ([^;]+);/g)
const dart = group => entries(read(`lib/src/${group}.dart`), /static const (\w+) = ([^;]+);/g)
const css = source => entries(source, /--p-([\w-]+): ([^;]+);/g)
const theme = read('theme.scss')
const root = css(theme.match(/:root \{([^}]+)\}/)?.[1] ?? '')
const values = { Rust: {}, SCSS: {}, Dart: {} }

function entries(source, pattern) {
  return Object.fromEntries(Array.from(source.matchAll(pattern), ([, key, value]) => [name(key), value]))
}

function parse(value, pattern, convert = (...parts) => parts.map(Number)) {
  const match = value?.match(pattern)
  return match ? convert(...match.slice(1)) : value
}

for (const group of ['size', 'icon', 'spacing', 'radius']) {
  for (const [key, value] of Object.entries(rust(group))) values.Rust[`${group}-${key}`] = Number(value)
  if (group === 'spacing' || group === 'radius') {
    for (const [key, value] of Object.entries(dart(group))) values.Dart[`${group}-${key}`] = Number(value)
  }
}
for (const [, key, size, icon] of read('lib/src/size.dart').matchAll(/(\w+)\(([\d.]+), ([\d.]+)\)/g)) {
  values.Dart[`size-${key}`] = Number(size)
  values.Dart[`icon-${key}`] = Number(icon)
}
for (const [key, value] of Object.entries(root)) {
  if (/^(size|icon|spacing|radius)-/.test(key)) values.SCSS[key] = parse(value, /^([\d.]+)px$/, Number)
  if (key.startsWith('shadow-')) values.SCSS[key] = parse(value, /^0 (\d+)px (\d+)px rgb\(0 0 0 \/ (\d+)%\)$/)
  if (key.startsWith('transition-')) {
    values.SCSS[key] = parse(value.replace(/ linear$/, ' cubic-bezier(0, 0, 1, 1)'), /^(\d+)ms cubic-bezier\(([^)]+)\)$/, transition)
  }
}

function transition(ms, curve) {
  return [Number(ms), ...curve.split(',').map(Number)]
}
for (const [key, value] of Object.entries(rust('motion'))) {
  values.Rust[`transition-${key}`] = parse(value, /^Transition \{ duration_ms: (\d+), easing: \[([^\]]+)\], \}$/, transition)
}
const motion = dart('motion')
for (const [key, value] of Object.entries(motion)) {
  if (key.endsWith('-curve') && key.slice(0, -6) in motion) continue
  values.Dart[`transition-${key}`] = value === 'Duration.zero' ? [0, 0, 0, 1, 1] :
    parse(`${value} ${motion[`${key}-curve`]}`, /^Duration\(milliseconds: (\d+)\) Cubic\(([^)]+)\)$/, transition)
}
for (const [key, value] of Object.entries(rust('shadow'))) {
  values.Rust[`shadow-${key}`] = parse(value, /^Shadow \{ offset_y: ([\d.]+), blur: ([\d.]+), opacity_percent: (\d+), \}$/)
}
for (const [key, value] of Object.entries(dart('shadow'))) {
  values.Dart[`shadow-${key}`] = parse(value,
    /^BoxShadow\( color: Color.from\(alpha: ([\d.]+), red: 0, green: 0, blue: 0\), offset: Offset\(0, (\d+)\), blurRadius: (\d+), \)$/,
    (alpha, offset, blur) => [+offset, +blur, +alpha * 100])
}

for (const [platform, fonts] of [[values.Rust, rust('font')], [values.Dart, dart('typography')]]) {
  for (const [key, value] of Object.entries(fonts)) {
    platform[`font-${key}`] = key.startsWith('label-') ? Number(value.replace('FontWeight.w', '')) : value.replace(/['"]/g, '')
  }
}
const fonts = css(theme.match(/:where\(:root, \[lang\]\) \{([^&]+)/)?.[1] ?? '')
for (const [key, value] of Object.entries(fonts)) {
  if (key === 'font-label') {
    const [, weight, size, height] = value.match(/^(\d+) (\d+)px\/([\d.]+) var\(--p-font-sans\)$/) ?? []
    Object.assign(values.SCSS, { 'font-label-weight': +weight, 'font-label-size': +size, 'font-label-line-height': +height })
  } else {
    const family = key === 'font-cjk' ? value : value.replace(/, var\(--p-font-cjk\), .+$/, '')
    values.SCSS[key] = family.replaceAll("'", '')
  }
}
for (const [, locale, family] of theme.matchAll(/:lang\(([^)]+)\)\) \{ --p-font-cjk: '([^']+)';/g)) {
  values.SCSS[locale === 'ja' ? 'font-ja' : 'font-cjk-tc'] = family
}

const pairs = rust('color')
const getters = entries(read('lib/src/color.dart'), /Color get (\w+) => ([^;]+);/g)
const colors = Object.fromEntries(Object.entries(root).filter(([key]) => !/^(size|icon|radius|spacing|shadow|transition)-/.test(key)))
for (const mode of ['light', 'dark']) {
  const block = mode === 'light' ? /\[data-theme='light'\]\) \{([^}]+)\}/ : /@mixin dark \{([^}]+)\}/
  const palette = { ...colors, ...css(theme.match(block)?.[1] ?? '') }
  delete palette['color-scheme']
  const token = key => `${mode}.${key}`
  const alpha = pairs[`overlay-alpha-${mode}`]
  for (const [key, pair] of Object.entries(pairs)) {
    if (/^overlay-alpha-(light|dark)$/.test(key)) continue
    const parts = pair.match(/^pair\(([^,]+), ([^)]+)\)$/)
    const value = parts ? parts[mode === 'light' ? 1 : 2] : pair
    values.Rust[token(key)] = value.startsWith('0x')
      ? value.slice(2).toLowerCase() + (key === 'overlay' ? alpha?.slice(2) : 'ff')
      : name(value.replace(`.${mode}`, ''))
  }
  for (const [key, getter] of Object.entries(getters)) {
    const parts = getter.match(/^_dark \? (.+) : (.+)$/)
    const value = parts ? parts[mode === 'dark' ? 1 : 2] : getter
    values.Dart[token(key)] = parse(value.startsWith('const ') ? value.toLowerCase() : name(value), /^const color\(0x([a-f0-9]{2})([a-f0-9]{6})\)$/, (a, rgb) => rgb + a)
  }
  for (const [key, value] of Object.entries(palette)) {
    values.SCSS[token(key)] = parse(value, /^#([\da-f]+)$/i, hex => {
      const rgb = hex.length === 3 ? [...hex].map(c => c + c).join('') : hex
      return rgb.toLowerCase() + (rgb.length === 6 ? 'ff' : '')
    }).replace(/^var\(--p-([\w-]+)\)$/, '$1')
  }
}

const aliases = dart('theme')
for (const [key, expected] of Object.entries({
  fast: 'SakuraMotion.fast',
  radius: 'BorderRadius.all(Radius.circular(SakuraRadius.md))',
})) {
  if (aliases[key] !== expected) {
    console.error(`Sakura.${key} expected ${expected}, got ${aliases[key] ?? 'missing'}`)
    process.exitCode = 1
  }
}

const keys = new Set(Object.values(values).flatMap(Object.keys))
for (const key of keys) {
  const row = Object.entries(values).map(([platform, tokens]) => [platform, JSON.stringify(tokens[key]) ?? 'missing'])
  if (new Set(row.map(([, value]) => value)).size > 1) {
    console.error(key, ...row.map(([platform, value]) => `${platform}=${value}`))
    process.exitCode = 1
  }
}
if (!process.exitCode) console.log(`${keys.size} shared token values match across Rust, SCSS and Dart`)
