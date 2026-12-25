import { ref, type ComputedRef, type InjectionKey } from 'vue'

export const componentNameKey: InjectionKey<ComputedRef<string>> = Symbol()

export type Examples = Record<string, Record<string, string>>
export const examplesKey: InjectionKey<ComputedRef<Examples>> = Symbol()
export const frameworkKey: InjectionKey<ComputedRef<string>> = Symbol()

type Option = string | number
export type Control = Option | boolean | readonly Option[]
  | { options: readonly Option[], default: Option }
  | { default: number, min: number, max: number }

export type Values = Record<string, string | number | boolean>

export type Size = typeof sizes.options[number]

export type PlaygroundMeta = { title: string, group: string, order: number, custom?: true }

type ControlValue<T extends Control> = T extends boolean ? boolean
  : T extends string ? string
  : T extends readonly Option[] ? T extends readonly [] ? '' : T[number]
  : T extends { options: readonly Option[], default: Option } ? T['options'][number] | T['default']
  : number

export function definePlayground<const T extends Record<string, Control>>(controls: T) {
  type State = { -readonly [K in keyof T]: ControlValue<T[K]> }
  const values = ref(controlDefaults(normalizeControls(controls)) as State)
  return { controls, values }
}

export function normalizeControls(controls: Record<string, Control>, props: Values = {}) {
  return Object.entries(controls).map(([key, control]) => {
    const value = props[key]
    if (typeof control !== 'object') return { key, value: value ?? control }
    if ('min' in control) return { key, value: value ?? control.default, range: control }
    const options = 'options' in control ? control.options : control
    return { key, options, value: value ?? ('default' in control ? control.default : options[0] ?? '') }
  })
}

export function controlDefaults(fields: ReturnType<typeof normalizeControls>, text?: string): Values {
  const result: Values = {}
  if (text !== undefined) result.text = text
  for (const field of fields) result[field.key] = field.value
  return result
}

export const sizes = { options: ['sm', 'md', 'lg'], default: 'md' } as const
export const variants = ['neutral', 'accent', 'info', 'success', 'warning', 'danger'] as const

export function escapeMarkup(value: string) {
  return value.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;').replaceAll("'", '&#39;').replaceAll('{', '&#123;').replaceAll('}', '&#125;')
}

export function attributes(values: Values, defaults: Values = {}) {
  return Object.entries(values).map(([key, value]) => {
    if (value === false && defaults[key] !== true) return ''
    if (value === true) return ` ${key}`
    if (typeof value === 'string') return ` ${key}="${escapeMarkup(value)}"`
    return ` :${key}="${value}"`
  }).join('')
}

export function formAttrs({ size, disabled }: { size: Size, disabled: boolean }) {
  return (size === 'md' ? '' : ` size="${size}"`) + (disabled ? ' disabled' : '')
}

export const fieldSetup = "import { ref } from 'vue'\n\nconst value = ref('')"

export function fieldExample(component: string, label: string, attributes: string, options: {
  size: string
  placeholder: string
  disabled: boolean
  readonly: boolean
  message: string
}) {
  const { size, placeholder, disabled, readonly, message } = options
  const attrs = [
    attributes,
    size !== 'md' && ` size="${size}"`,
    placeholder && ` placeholder="${escapeMarkup(placeholder)}"`,
    disabled && ' disabled',
    readonly && ' readonly',
    message && ' aria-invalid="true" aria-describedby="field-error"',
  ].filter(Boolean).join('')
  const error = message ? `\n<p id="field-error" role="alert">${escapeMarkup(message)}</p>` : ''
  return `<label for="field">${escapeMarkup(label)}</label>\n<${component} id="field" v-model="value"${attrs} />${error}`
}

export function reactTemplate(source: string) {
  const code = source.replaceAll('\r\n', '\n').trimEnd()
  const start = code.indexOf('export default function Example(')
  const end = code.lastIndexOf('\n}')
  if (start < 0 || end < start) return ''
  const expression = code.slice(start, end).match(/^  return (.*)$/ms)?.[1].trimEnd().replace(/;$/, '') ?? ''
  if (expression.startsWith('(\n') && expression.endsWith('\n  )')) {
    return expression.slice(2, -4).replace(/^    /gm, '')
  }
  return expression.replace(/^  /gm, '').replace(/^\((<.*>)\)$/, '$1')
}

export function composeSource(example: string, imports: string[], setupCode?: string) {
  return `<script setup lang="ts">
import { ${imports.join(', ')} } from '@puniyu/design/vue'${setupCode ? '\n\n' + setupCode : ''}
</script>

<template>
  ${example.replaceAll('\n', '\n  ')}
</template>`
}

export function extractSource(raw: string): { example: string, source: string } {
  let source = raw.replaceAll('\r\n', '\n').trim()
  const metadata = /^<script(?![^>]*\bsetup\b)[^>]*>[\s\S]*?^<\/script>\s*/m
  source = source.replace(metadata, '').replace(/^<example\b[^>]*>[\s\S]*?^<\/example>\s*/gm, '').trim()
  const start = source.indexOf('<template>') + '<template>'.length
  const end = source.lastIndexOf('</template>')
  const example = source.slice(start, end).replace(/^  /gm, '').trim()
  return { example, source }
}
