import { readFileSync, readdirSync } from 'node:fs'
import { basename, join } from 'node:path'
import ts from 'typescript'
import type { Plugin } from 'vite'
import { parse } from 'vue/compiler-sfc'

export type Row = { factory?: string, positional?: boolean, name: string, type: string, initial?: string, required?: boolean, kind: 'props' | 'events' | 'slots' }

function row(name: string, type: string, initial?: string, required?: boolean): Row {
  const kind = /^on[A-Z_]|^before_?[Cc]lose$/.test(name) ? 'events'
    : /^(children?|child|render[A-Z].*|.*Builder)$/.test(name) || /ReactNode|Widget|IntoElement/.test(type) ? 'slots' : 'props'
  if (initial && /\b(?:t|translate|useI18n)\s*\(/.test(initial)) initial = undefined
  return { name, type: type.replace(/\s+/g, ' '), initial, required, kind }
}

function defaults(binding: ts.BindingName) {
  const values = new Map<string, string>()
  if (ts.isObjectBindingPattern(binding)) for (const field of binding.elements) {
    if (!field.dotDotDotToken) values.set((field.propertyName ?? field.name).getText(), field.initializer?.getText() ?? '')
  }
  return values
}

function vue(source: string) {
  const { scriptSetup, template } = parse(source).descriptor
  const file = ts.createSourceFile('setup.ts', scriptSetup?.content.replace(/^defineProps</gm, 'const props = defineProps<') ?? '', ts.ScriptTarget.Latest, true)
  const rows: Row[] = []
  for (const statement of file.statements) {
    if (!ts.isVariableStatement(statement)) continue
    for (const declaration of statement.declarationList.declarations) {
      const call = declaration.initializer
      if (!call || !ts.isCallExpression(call)) continue
      const macro = call.expression.getText()
      const type = call.typeArguments?.[0]
      if (!type) continue
      if (macro === 'defineModel') {
        const name = call.arguments.find(ts.isStringLiteral)?.text ?? 'modelValue'
        const options = call.arguments.find(ts.isObjectLiteralExpression)?.properties.filter(ts.isPropertyAssignment)
        const initial = options?.find(p => p.name.getText() === 'default')?.initializer.getText().replace(/^\(\) => /, '')
        rows.push(row(name, type.getText(), initial, options?.some(p => p.getText() === 'required: true')),
          { name: 'update:' + name, type: '[value: ' + type.getText() + ']', kind: 'events' })
      } else if ((macro === 'defineProps' || macro === 'defineEmits') && ts.isTypeLiteralNode(type)) {
        const values = defaults(declaration.name)
        for (const p of type.members) {
          if (!ts.isPropertySignature(p) || !p.type) continue
          const name = p.name.getText().replace(/['"]/g, '')
          const text = p.type.getText()
          if (macro === 'defineEmits') rows.push({ name, type: text, kind: 'events' })
          else rows.push(row(name, text, values.get(name) || (p.questionToken && text === 'boolean' ? 'false' : undefined), !p.questionToken))
        }
      }
    }
  }
  for (const [, attrs] of (template?.content ?? '').matchAll(/<slot\b([^>]*)>/g)) {
    const name = attrs.match(/name="([^"]+)"/)?.[1] ?? 'default'
    const scope = Array.from(attrs.matchAll(/\s:([\w-]+)/g), m => m[1])
    if (!rows.some(r => r.kind === 'slots' && r.name === name)) rows.push({ name, type: scope.length ? '{ ' + scope.join(', ') + ' }' : '—', kind: 'slots' })
  }
  return rows
}

function nativeProp(component: string, key: string) {
  const choice = ['Checkbox', 'Radio', 'Switch'].includes(component)
  const field = choice || /^(Input|InputNumber|Textarea|Slider|Select|DatePicker|TimePicker|ColorPicker|Autocomplete)$/.test(component)
  if (key === 'children') return !field || choice || component === 'Select'
  if (!field) return false
  if (['checked', 'defaultChecked'].includes(key)) return choice
  if (['min', 'max', 'step'].includes(key)) return ['InputNumber', 'Slider', 'DatePicker', 'TimePicker'].includes(component)
  return ['value', 'defaultValue', 'onChange', 'disabled', 'placeholder', 'required', 'readOnly', 'name', 'rows'].includes(key)
}

function react(program: ts.Program, name: string) {
  const checker = program.getTypeChecker()
  const rows = new Map<string, Row>()
  const alternatives = new Map<string, Set<string>>()
  for (const file of program.getSourceFiles()) {
    if (file.isDeclarationFile || !file.text.includes('function P' + name)) continue
    for (const fn of file.statements) {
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
  }
  return [...rows.values()]
}

function split(args: string) {
  let depth = 0
  let start = 0
  const fields: string[] = []
  for (let i = 0; i < args.length; i++) {
    if ('<(['.includes(args[i])) depth++
    if ('>)]'.includes(args[i]) && args[i - 1] !== '-') depth--
    if (!depth && args[i] === ',') {
      fields.push(args.slice(start, i).trim())
      start = i + 1
    }
  }
  return [...fields, args.slice(start).trim()].filter(Boolean)
}

function flutter(source: string, name: string): Row[] {
  const block = source.match(new RegExp('class P' + name + '\\b[^\n]*\\{([\\s\\S]*?)^}', 'm'))
  if (!block) return []
  const parent = block[0].match(/extends P(\w+)/)?.[1]
  const inherited = parent ? flutter(source, parent) : []
  const fields = new Map<string, string>()
  for (const [, type, names] of block[1].matchAll(/^  final (.+?)\s+(\w+(?:, \w+)*);/gm)) {
    for (const field of names.split(', ')) fields.set(field, type)
  }
  const constructors = new RegExp('^  (?:const )?P' + name + '(\\.\\w+)?\\(([^{}]*)\\{([\\s\\S]*?)\\}\\)', 'gm')
  return Array.from(block[1].matchAll(constructors)).flatMap(params => {
    const positional = split(params[2])
    return [...positional, ...split(params[3])].flatMap((field, index) => {
      const [, required, explicit, key, initial] = field.match(/^(required )?(?:this\.|super\.|(.+?) )(\w+)(?: = (.+))?$/s) ?? []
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

function nsh(source: string, name: string) {
  const key = name === 'Text' ? 'p_text' : name.replace(/[A-Z]/g, c => '_' + c.toLowerCase()).slice(1)
  const fn = source.match(new RegExp('^pub fn ' + key + '(?:<[^\n]*>)?\\(([^{}]*?)\\)(?: -> (\\w+)(?:<[^\n]*>)?)?(?: |\nwhere\n(?:    [^\n]+\n)+)\\{\n([\\s\\S]*?)^}', 'm'))
  if (!fn) return []
  const rows = split(fn[1]).map(arg => {
    const [key, ...type] = arg.split(': ')
    return row(key, type.join(': '), undefined, true)
  })
  if (!fn[2]) return rows
  const target = source.match(new RegExp('pub type ' + fn[2] + ' = (\\w+);'))?.[1] ?? fn[2]
  const impl = new RegExp('^impl(?:<.*>)? ' + target + '\\b[^\n]*\\n([\\s\\S]*?)^}', 'gm')
  for (const [, body] of source.matchAll(impl)) {
    const methods = body.replace('field_options!();', source.match(/macro_rules! field_options \{([\s\S]*?)^}/m)?.[1] ?? '')
    for (const [, method, args, field] of methods.matchAll(/pub fn (\w+)(?:<[^\n]*>)?\(\s*(?:mut )?self\s*(?:,\s*([\s\S]*?))?\) -> Self\s*\{(?:\s*self\.(\w+) =)?/g)) {
      const params = split(args ?? '')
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

export function apiPlugin(): Plugin {
  let cache: { program: ts.Program, dart: string, rust: string } | undefined
  const modules = new Set<string>()
  function invalidate() { cache = undefined }
  return {
    name: 'playground-api',
    enforce: 'pre',
    buildStart: invalidate,
    watchChange: invalidate,
    handleHotUpdate({ file, server, modules: affected }) {
      if (!/\/packages\/(vue|react|nsh|flutter)\/.*\.(vue|tsx?|dart|rs)$/.test(file)) return
      invalidate()
      const updates = new Set(affected)
      for (const id of modules) {
        const mod = server.moduleGraph.getModuleById(id)
        if (mod) updates.add(mod)
      }
      return [...updates]
    },
    resolveId(id) {
      if (id.endsWith('.vue?component-api')) return '\0component-api:' + basename(id.split('?')[0], '.vue')
    },
    load(id) {
      if (!id.startsWith('\0component-api:')) return
      const name = id.slice('\0component-api:'.length)
      const root = join(import.meta.dirname, '../../../../../packages')
      const files = (dir: string, extension: string) => readdirSync(join(root, dir), { recursive: true, encoding: 'utf8' })
        .filter(path => path.endsWith(extension)).map(path => join(root, dir, path))
      const read = (path: string) => {
        this.addWatchFile(path)
        return readFileSync(path, 'utf8')
      }
      const file = files('vue/src', '.vue').find(path => basename(path) === name + '.vue')
      modules.add(id)
      if (!cache) {
        const dart = files('flutter/lib/src', '.dart').map(read).join('\n')
        const rust = files('nsh/src', '.rs').map(read).join('\n')
        const reactFiles = files('react/src', '.tsx')
        for (const path of [...reactFiles, ...files('react/src', '.ts')]) this.addWatchFile(path)
        const program = ts.createProgram(reactFiles, { strict: true, target: ts.ScriptTarget.ESNext, module: ts.ModuleKind.ESNext, moduleResolution: ts.ModuleResolutionKind.Bundler, jsx: ts.JsxEmit.ReactJSX })
        cache = { program, dart, rust }
      }
      const { program, dart, rust } = cache
      const source = file ? read(file) : ''
      const data = {
        vue: vue(source), react: react(program, name),
        flutter: flutter(dart, name),
        nsh: nsh(rust, name),
      }
      if (name === 'Cron') {
        const model = data.vue.find(item => item.name === 'modelValue')
        if (model?.initial) model.initial = model.initial.replace(/^.*=> props\.precision === 'second' \? (.+) : (.+)$/, 'auto / minute → $2, second → $1')
      }
      if (name === 'Toast') {
        for (const rows of [data.vue, data.react]) rows.push(row('toast(message)', 'string', undefined, true),
          row('options.type', 'ToastOptions["type"]'), row('options.duration', 'number', '3000'))
        data.flutter.push(row('toast(message)', 'String', undefined, true), row('type', 'PToastType', 'PToastType.info'), row('duration', 'Duration', 'const Duration(seconds: 3)'))
      }
      return 'export default ' + JSON.stringify(data)
    },
  }
}
