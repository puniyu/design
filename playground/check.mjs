import { readFileSync, readdirSync } from 'node:fs'
import { join } from 'node:path'
import ts from 'typescript'
import { parse } from 'vue/compiler-sfc'
import { visitExpressions } from './src/i18n/snippets.ts'

const root = join(import.meta.dirname, 'src')
const read = path => readFileSync(join(root, path), 'utf8')
const locales = ['zh-CN', 'en-US', 'zh-TW', 'ja-JP']
const errors = []

function flatten(object, path, prefix = '') {
  const result = new Map()
  for (const [key, value] of Object.entries(object)) {
    const name = prefix + key
    if (key === 'labels' && value && typeof value === 'object' && !Array.isArray(value)) {
      for (const entry of flatten(value, path, 'labels.')) result.set(...entry)
    } else if (typeof value === 'string') {
      if (!value.trim()) errors.push(`${path} ${name} must not be empty`)
      result.set(name, [...value.matchAll(/\{(\w+)\}/g)].map(match => match[1]).sort().join(','))
    } else errors.push(`${path} ${name} must be a string`)
  }
  return result
}

function check(directory, used) {
  let reference
  for (const locale of locales) {
    const path = `${directory}/${locale}.json`
    const messages = flatten(JSON.parse(read(path)), path)
    reference ??= messages
    for (const [key, placeholders] of reference) {
      if (!messages.has(key)) errors.push(`${path} missing ${key}`)
      else if (messages.get(key) !== placeholders) errors.push(`${path} ${key} placeholders [${messages.get(key)}] expected [${placeholders}]`)
    }
    for (const key of messages.keys()) if (!reference.has(key)) errors.push(`${path} extra ${key}`)
  }
  for (const key of used) if (!reference.has(key)) errors.push(`${directory} missing ${key}`)
  for (const key of reference.keys()) {
    if (!used.has(key) && !key.startsWith('labels.')) errors.push(`${directory} unused ${key}`)
  }
  console.log(`${directory} checked ${reference.size} keys in ${locales.length} locales`)
}

const ui = new Set()
const demo = new Set()
const dictionary = JSON.parse(read('i18n/demo/zh-CN.json'))
const namespaces = new Set(Object.keys(dictionary).map(key => key.split('.')[0]))
for (const file of readdirSync(root, { recursive: true })) {
  if (!/\.(vue|ts)$/.test(file)) continue
  const source = read(file)
  const descriptor = file.endsWith('.vue') ? parse(source, { filename: file }).descriptor : undefined
  const names = new Set(['demo', 'demoId'])
  function visit(node) {
    if (ts.isImportSpecifier(node) && names.has(node.propertyName?.text)) names.add(node.name.text)
    if (ts.isStringLiteralLike(node) && /^\w+\.\w+$/.test(node.text) && namespaces.has(node.text.split('.')[0])) demo.add(node.text)
    if (ts.isCallExpression(node) && ts.isIdentifier(node.expression)) {
      const name = node.expression.text
      const arg = node.arguments[0]
      if (arg && names.has(name) && ts.isStringLiteralLike(arg)) demo.add(arg.text)
      if (arg && name === 't') {
        const choices = ts.isConditionalExpression(arg) ? [arg.whenTrue, arg.whenFalse] : [arg]
        for (const choice of choices) if (ts.isStringLiteralLike(choice)) ui.add(choice.text)
      }
    }
    ts.forEachChild(node, visit)
  }
  const scripts = descriptor ? [descriptor.script?.content, descriptor.scriptSetup?.content] : [source]
  for (const script of scripts) if (script) visit(ts.createSourceFile('source.ts', script, ts.ScriptTarget.Latest))
  if (!descriptor) continue
  visitExpressions(descriptor.template, visit)
  for (const block of descriptor.customBlocks) {
    if (block.type !== 'example') continue
    for (const [, mode, key, number] of block.content.matchAll(/%%(\w+):([^%|]+)(?:\|([^%]+))?%%/g)) {
      if (!key.includes('.') && ['dart', 'nsh', 'case', 'enum', 'dartText'].includes(mode)) continue
      if (['markup', 'rust'].includes(mode) && ['label', 'error'].includes(key)) continue
      if (!/^\w+\.\w+$/.test(key)) errors.push(`${file} invalid marker key ${key}`)
      if (!['markup', 'js', 'template', 'dart', 'rust', 'format'].includes(mode)) errors.push(`${file} unknown marker ${mode}`)
      if (dictionary[key]?.includes('{number}') !== Boolean(number)) errors.push(`${file} invalid number substitution for ${key}`)
      demo.add(key)
    }
  }
}
check('i18n/locales', ui)
check('i18n/demo', demo)
const api = new Set(Array.from(read('components/Playground/api/describe.ts').matchAll(/\bmessages\.(\w+)/g), match => match[1]))
api.delete('labels')
check('components/Playground/api/locales', api)
if (errors.length) {
  console.error(errors.join('\n'))
  process.exitCode = 1
}
