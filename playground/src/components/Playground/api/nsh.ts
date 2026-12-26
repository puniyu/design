import { row, split, type Lookup } from './model'

export function rustKeys(source: string) {
  return [
    ...Array.from(source.matchAll(/^pub fn (\w+)/gm), m => 'fn:' + m[1]),
    ...Array.from(source.matchAll(/^pub type (\w+)/gm), m => 'alias:' + m[1]),
    ...Array.from(source.matchAll(/^impl(?:<.*>)? (\w+)/gm), m => 'impl:' + m[1]),
    ...Array.from(source.matchAll(/^macro_rules! (\w+)/gm), m => 'macro:' + m[1]),
  ]
}

export function nsh(lookup: Lookup, name: string) {
  const key = name.replace(/[A-Z]/g, c => '_' + c.toLowerCase()).slice(1)
  const sources = lookup('fn:' + key)
  const symbol = sources.length ? key : 'p_' + key
  const source = (sources.length ? sources : lookup('fn:' + symbol)).join('\n')
  const fn = source.match(new RegExp('^pub fn ' + symbol + '(?:<[^\n]*>)?\\(([^{}]*?)\\)(?: -> (\\w+)(?:<[^\n]*>)?)?(?: |\nwhere\n(?:    [^\n]+\n)+)\\{\n([\\s\\S]*?)^}', 'm'))
  if (!fn) return []
  const rows = split(fn[1], 'rust').map(arg => {
    const [key, ...type] = arg.split(/:\s+/)
    return row(key, type.join(': '), undefined, true)
  })
  if (!fn[2]) return rows
  const target = lookup('alias:' + fn[2]).join('\n').match(new RegExp('pub type ' + fn[2] + ' = (\\w+);'))?.[1] ?? fn[2]
  const impl = new RegExp('^impl(?:<.*>)? ' + target + '\\b[^\n]*\\n([\\s\\S]*?)^}', 'gm')
  for (const [, body] of lookup('impl:' + target).join('\n').matchAll(impl)) {
    const methods = body.replace(/(\w+)!\(\);/g, (_, macro: string) =>
      lookup('macro:' + macro).join('\n').match(new RegExp('macro_rules! ' + macro + ' \\{([\\s\\S]*?)^}', 'm'))?.[1] ?? '')
    for (const [, method, args, field] of methods.matchAll(/pub fn (\w+)(?:<[^\n]*>)?\(\s*(?:mut )?self\s*(?:,\s*([^{}]*?))?\)\s*->\s*Self\s*(?:where\s+[^{}]*)?\{(?:\s*self\.(\w+) =)?/g)) {
      const params = split(args ?? '', 'rust')
      if (!params.length) {
        rows.push(row(method, '()'))
        continue
      }
      const type = params.length === 1 ? params[0].replace(/^\w+: /, '') : '(' + params.join(', ') + ')'
      let value = fn[3].match(new RegExp('^ +' + (field ?? method) + ': ([^,\n]+),', 'm'))?.[1]
        ?? fn[3].match(new RegExp('\\.' + method + '\\((true|false|[\\d.]+|\\w+::\\w+)\\)'))?.[1]
      if (method.startsWith('on_') && /\|[^|]*\| \{\}/.test(value ?? '')) value = undefined
      value = value?.replace(/^String::new\(\)$/, '""').replace(/\.into\(\)$/, '')
      rows.push(row(method, type, value?.replace(/^Reactive::Static\((.*)\)$/, '$1').replace(/\.into_reactive\(\)$/, '')))
    }
  }
  return rows
}
