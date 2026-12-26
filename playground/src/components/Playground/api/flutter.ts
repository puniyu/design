import { row, split, type Lookup, type Row } from './model'

export function dartKeys(source: string) {
  const keys = Array.from(source.matchAll(/^class (P\w+)/gm), m => 'class:' + m[1])
  if (/^void toast\(/m.test(source)) keys.push('dart:toast')
  return keys
}

export function flutter(lookup: Lookup, name: string): Row[] {
  const source = lookup('class:P' + name).join('\n')
  if (name === 'Toast') {
    const params = lookup('dart:toast').join('\n').match(/void toast\(\s*(\w+) message,\s*\{([\s\S]*?)\}\)/)
    if (!params) return []
    return [row('toast(message)', params[1], undefined, true), ...split(params[2], 'dart').map(field => {
      const [type, key, , ...value] = field.split(/\s+/)
      return row(key, type, value.join(' '))
    })]
  }
  const block = source.match(new RegExp('class P' + name + '\\b[^\n]*\\{([\\s\\S]*?)^}', 'm'))
  if (!block) return []
  const parent = block[0].match(/extends P(\w+)(?:<[^>]*>)?\s*\{/)?.[1]
  const inherited = parent ? flutter(lookup, parent) : []
  const fields = new Map<string, string>()
  for (const [, type, names] of block[1].matchAll(/^  final (.+?)\s+(\w+(?:,\s*\w+)*);/gm)) {
    for (const field of names.split(/,\s*/)) fields.set(field, type)
  }
  const constructors = new RegExp('^  (?:(?:const|factory) )?P' + name + '(\\.\\w+)?\\(([^{}]*)\\{([\\s\\S]*?)\\}\\s*\\)', 'gm')
  return Array.from(block[1].matchAll(constructors)).flatMap(params => {
    const positional = split(params[2], 'dart')
    return [...positional, ...split(params[3], 'dart')].flatMap((field, index) => {
      const [, required, explicit, key, initial] = field.match(/^(required\s+)?(?:this\.|super\.|(.+?) )(\w+)(?:\s*=\s*(.+))?$/s) ?? []
      if (!key || key === 'key') return []
      const base = inherited.find(r => r.name === key)
      const value = initial && /^(?:const )?_/.test(initial) ? undefined : initial ?? base?.initial
      const result = row(key, explicit ?? fields.get(key) ?? base?.type ?? '—', value, !!required || index < positional.length)
      if (params[1]) result.factory = 'P' + name + params[1]
      if (index < positional.length) result.positional = true
      return [result]
    })
  })
}
