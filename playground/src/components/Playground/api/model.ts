import ts from 'typescript'

export type Row = { factory?: string, positional?: boolean, name: string, type: string, initial?: string, required?: boolean, kind: 'props' | 'events' | 'slots' }

export function row(name: string, type: string, initial?: string, required?: boolean): Row {
  const kind = /^on[A-Z_]|^before_?[Cc]lose$/.test(name) ? 'events'
    : /^(children?|child|render[A-Z].*|.*Builder)$/.test(name) || /ReactNode|Widget|IntoElement/.test(type) ? 'slots' : 'props'
  if (initial && /\b(?:t|translate|useI18n)\s*\(/.test(initial)) initial = undefined
  return { name, type: type.replace(/\s+/g, ' '), initial, required, kind }
}

export type Lookup = (key: string) => string[]

export function split(args: string, language: 'dart' | 'rust') {
  let depth = 0
  let start = 0
  const fields: string[] = []
  for (let i = 0; i < args.length; i++) {
    const char = args[i]
    if (char === '"' || (char === "'" && language === 'dart')) {
      while (++i < args.length && args[i] !== char) if (args[i] === '\\') i++
      continue
    }
    if ('<([{'.includes(char)) depth++
    if ('>)]}'.includes(char) && !['-', '='].includes(args[i - 1])) depth--
    if (!depth && args[i] === ',') {
      fields.push(args.slice(start, i).trim())
      start = i + 1
    }
  }
  return [...fields, args.slice(start).trim()].filter(Boolean)
}

export function defaults(binding: ts.BindingName) {
  const values = new Map<string, string>()
  if (ts.isObjectBindingPattern(binding)) for (const field of binding.elements) {
    if (!field.dotDotDotToken) values.set((field.propertyName ?? field.name).getText(), field.initializer?.getText() ?? '')
  }
  return values
}

export function toast() {
  return [row('toast(message)', 'string', undefined, true), row('options.type', 'ToastOptions["type"]'), row('options.duration', 'number', '3000')]
}
