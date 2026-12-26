import { demo } from '@/locale'
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { dartString } from '@/components/Playground/flutter'
import { nshString } from '@/components/Playground/nsh'

function jsText(text: string) {
  return JSON.stringify(text).slice(1, -1).replaceAll("'", "\\'").replaceAll('<', '\\u003c')
}

const escapes = {
  markup: escapeMarkup,
  js: jsText,
  template: (text: string) => jsText(text).replace(/[`$]/g, '\\$&'),
  dart: (text: string) => dartString(text).slice(1, -1),
  rust: (text: string) => nshString(text).slice(1, -1),
  format: (text: string) => nshString(text).slice(1, -1).replace(/[{}]/g, '$&$&'),
}

export function renderExample(source: string, tokens: Record<string, string>, framework: string) {
  return source.replace(/%%([\w:-]+|([a-z]+):(\w+\.\w+)(?:\|([^%]+))?)%%/g, (marker, token, mode: keyof typeof escapes, key, number) => {
    if (key) return number ? demo(key).split('{number}').map(escapes[mode]).join(number) : escapes[mode](demo(key))
    const [context, field] = token.split(':')
    if (field && Object.hasOwn(tokens, field)) {
      if (context === 'markup') return escapeMarkup(tokens[field])
      if (context === 'rust') return escapes.rust(tokens[field])
      if (context === 'dartText') return escapes.dart(tokens[field])
    }
    if (Object.hasOwn(tokens, token)) return tokens[token]
    return framework === 'flutter' && token.startsWith('dart:') ? 'null' : marker
  })
}

export function vueLiteral(value: string) {
  const text = jsText(value).replaceAll('\\"', '\\u0022').replaceAll('&', '\\u0026').replaceAll('}', '\\u007d')
  return `'${text}'`
}

export function renderVue(source: string) {
  return source.replace(/\0(markup|literal|single):([^\0]+)\0/g, (_, mode, key) => {
    const value = demo(key)
    if (mode === 'markup') return escapeMarkup(value)
    const literal = vueLiteral(value)
    return mode === 'single' ? literal.replaceAll("'", '&#39;') : literal
  })
}
