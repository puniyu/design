import ts from 'typescript'
import { defaults, row, toast, type Row } from './model'

function nativeProp(component: string, key: string) {
  const choice = ['Checkbox', 'Radio', 'Switch'].includes(component)
  const field = choice || /^(Input|InputNumber|Textarea|Slider|Select|DatePicker|TimePicker|ColorPicker|Autocomplete)$/.test(component)
  if (key === 'children') return !field || choice || component === 'Select'
  if (!field) return false
  if (['checked', 'defaultChecked'].includes(key)) return choice
  if (['min', 'max', 'step'].includes(key)) return ['InputNumber', 'Slider', 'DatePicker', 'TimePicker'].includes(component)
  return ['value', 'defaultValue', 'onChange', 'disabled', 'placeholder', 'required', 'readOnly', 'name', 'rows'].includes(key)
}

export function react(program: ts.Program, path: string, name: string) {
  const checker = program.getTypeChecker()
  const rows = new Map<string, Row>()
  const alternatives = new Map<string, Set<string>>()
  for (const fn of program.getSourceFile(path)?.statements ?? []) {
    if (!ts.isFunctionDeclaration(fn) || fn.name?.text !== 'P' + name || !fn.parameters.length) continue
    const param = fn.parameters[0]
    const values = defaults(param.name)
    const props = checker.getTypeAtLocation(param)
    for (const type of props.isUnion() ? props.types : [props]) for (const prop of type.getProperties()) {
      const key = prop.name
      if (prop.declarations?.every(d => d.getSourceFile().isDeclarationFile) && !values.has(key) && !nativeProp(name, key)) continue
      const text = checker.typeToString(checker.getTypeOfSymbolAtLocation(prop, param), param, ts.TypeFormatFlags.NoTruncation).replace(/ \| undefined$/, '').replaceAll('import("react").', 'React.').replace(/import\("\.[^"]+"\)\./g, '')
      if (text === 'undefined' || text === 'never') continue
      const types = alternatives.get(key) ?? new Set<string>()
      types.add(text)
      alternatives.set(key, types)
      const union = [...types].map(t => types.size > 1 && t.includes('=>') ? '(' + t + ')' : t).join(' | ')
      rows.set(key, row(key, union, values.get(key) || undefined, !props.isUnion() && !(prop.flags & ts.SymbolFlags.Optional)))
    }
  }
  const result = [...rows.values()]
  if (name === 'Toast') result.push(...toast())
  return result
}
