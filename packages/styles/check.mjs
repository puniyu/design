import { readFileSync } from 'node:fs'

const read = path => readFileSync(new URL(path, import.meta.url), 'utf8').replace(/\s+/g, ' ')
const name = key => key.replace(/([a-z])([A-Z])/g, '$1-$2').toLowerCase().replaceAll('_', '-').replace(/^xl(\d)$/, '$1xl')
const rust = group => entries(read(`src/${group}.rs`), /pub const (\w+): [^=]+ = ([^;]+);/g)
const dart = group => entries(read(`lib/src/${group}.dart`), /static const (\w+) = ([^;]+);/g)
const css = source => entries(source, /--p-([\w-]+): ([^;]+);/g)
const theme = read('theme.scss')
const root = css(theme.match(/:root \{(.+?) \}/)?.[1] ?? '')
const values = { Rust: {}, SCSS: {}, Dart: {} }

function entries(source, pattern) {
  const result = {}
  for (const [, key, value] of source.matchAll(pattern)) {
    if (Object.hasOwn(result, name(key))) throw new Error(`Duplicate token ${key}`)
    result[name(key)] = value
  }
  return result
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
const sizes = read('lib/src/size.dart')
for (const [, key, size, icon, background, radius] of sizes.matchAll(/(\w+)\(([\d.]+), ([\d.]+), ([\d.]+), ([\d.]+)\)/g)) {
  values.Dart[`size-${key}`] = Number(size)
  values.Dart[`icon-${key}`] = Number(icon)
  values.Dart[`icon-bg-${key}`] = Number(background)
  values.Dart[`icon-radius-${key}`] = Number(radius)
}
for (const [, group, body] of sizes.matchAll(/class Sakura(Size|Icon|Layer) \{([^}]+)\}/g)) {
  for (const [key, value] of Object.entries(entries(body, /static const (\w+) = ([^;]+);/g))) {
    values.Dart[`${group.toLowerCase()}-${key}`] = Number(value)
  }
}
for (const [key, value] of Object.entries(rust('lib'))) values.Rust['layer-' + key] = Number(value)
const breakpoints = entries(read('mixins.scss'), /\$(tablet|desktop): (\d+px);/g)
for (const [key, raw] of Object.entries(root)) {
  const value = raw.replace(/^#\{mixins\.\$(\w+)\}$/, (_, key) => breakpoints[key])
  if (/^(size|icon|spacing|radius)-/.test(key)) values.SCSS[key] = parse(value, /^([\d.]+)px$/, Number)
  if (key.startsWith('layer-') || key === 'icon-stroke') values.SCSS[key] = Number(value)
  if (key.startsWith('shadow-')) values.SCSS[key] = parse(value, /^0 (\d+)px (\d+)px rgb\(0 0 0 \/ (\d+)%\)$/)
  if (key.startsWith('transition-')) {
    const role = key.slice('transition-'.length)
    const duration = root[`duration-${role}`]
    const easing = root[`easing-${role}`]
    if (value !== `var(--p-duration-${role}) var(--p-easing-${role})`) throw new Error(`Invalid ${key} references`)
    const curve = easing === 'linear' ? 'cubic-bezier(0, 0, 1, 1)' : easing
    values.SCSS[key] = parse(`${duration} ${curve}`, /^(\d+)ms cubic-bezier\(([^)]+)\)$/, transition)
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
    const style = value.match(/^(?:style|SakuraText)\((.+)\)$/)
    if (style) {
      const [family, weight, size, height, tracking = 0] = style[1].split(',').map(part => part.trim()).filter(Boolean)
      const number = part => Number((fonts[name(part)] ?? part).replace('FontWeight.w', ''))
      platform['font-' + key] = [name(family), number(weight), number(size), number(height), Number(tracking)]
      continue
    }
    platform[`font-${key}`] = key.startsWith('label-') ? Number(value.replace('FontWeight.w', '')) : value.replace(/['"]/g, '')
  }
}
const fonts = css(theme.match(/:where\(:root, \[lang\]\) \{([^&]+)/)?.[1] ?? '')
for (const [key, value] of Object.entries(fonts)) {
  if (!['font-cjk', 'font-sans', 'font-heading', 'font-mono'].includes(key)) {
    const [, weight, size, height, family] = value.match(/^(\d+) (\d+)px\/([\d.]+) var\(--p-font-(\w+)\)$/) ?? []
    const tracking = root[key.replace('font-', 'tracking-')] ?? '0em'
    values.SCSS[key] = [family, +weight, +size, +height, parse(tracking, /^(-?[\d.]+)em$/, Number)]
    if (key === 'font-label') Object.assign(values.SCSS, { 'font-label-weight': +weight, 'font-label-size': +size, 'font-label-line-height': +height })
  } else {
    const family = key === 'font-cjk' ? value : value.replace(/, var\(--p-font-cjk\), .+$/, '')
    values.SCSS[key] = family.replaceAll("'", '')
  }
}
const locales = new Map()
for (const [, selectors, family] of theme.matchAll(/&:where\(([^{}]+)\) \{ --p-font-cjk: '([^']+)';/g)) {
  for (const selector of selectors.split(', ')) {
    const locale = selector.match(/^:lang\(([\w-]+)\)$/)?.[1]
    if (!locale || locales.has(locale)) throw new Error(`Invalid locale selector ${selector}`)
    locales.set(locale, family)
  }
}
values.SCSS['font-ja'] = locales.get('ja')
values.SCSS['font-cjk-tc'] = locales.get('zh-Hant')
for (const locale of ['zh-TW', 'zh-HK', 'zh-MO']) {
  if (locales.get(locale) !== locales.get('zh-Hant')) throw new Error(`Invalid font for ${locale}`)
}

const pairs = rust('color')
const getters = entries(read('lib/src/color.dart'), /Color get (\w+) => ([^;]+);/g)
const colors = Object.fromEntries(Object.entries(root).filter(([key]) => !/^(size|icon|radius|spacing|shadow|transition|duration|easing|layer|tracking)-/.test(key)))
for (const mode of ['light', 'dark']) {
  const block = mode === 'light' ? /\[data-theme='light'\]\) \{([^}]+)\}/ : /@mixin dark \{([^}]+)\}/
  const palette = { ...colors, ...css(theme.match(block)?.[1] ?? '') }
  if (palette['color-scheme'] !== mode) throw new Error(`Invalid ${mode} color-scheme`)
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

for (const [platform, tokens] of Object.entries(values)) {
  for (const [key, value] of Object.entries(tokens)) {
    if (!/^(light|dark)\./.test(key)) continue
    const [mode, role] = key.split('.')
    const alias = role === 'link' ? 'accent-foreground' : mode === 'dark' ? 'primary' : 'primary-foreground'
    const valid = role === 'link' || role === 'checked-border'
      ? value === alias && Object.hasOwn(tokens, `${mode}.${alias}`)
      : role === 'overlay' ? /^[a-f0-9]{8}$/.test(value) : /^[a-f0-9]{6}ff$/.test(value)
    if (!valid) throw new Error(`Invalid ${platform} color ${key} = ${value}`)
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
