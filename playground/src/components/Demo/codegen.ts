import type { Size, Values } from './defineDemo'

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

export function composeSource(example: string, imports: string[], setupCode?: string) {
  return `<script setup lang="ts">
import { ${imports.join(', ')} } from '@puniyu/design'
import '@puniyu/design/style.css'${setupCode ? '\n\n' + setupCode : ''}
</script>

<template>
  ${example.replaceAll('\n', '\n  ')}
</template>`
}

export function extractSource(raw: string): { example: string, source: string } {
  let source = raw.replaceAll('\r\n', '\n').trim()
  const metadata = /^<script(?![^>]*\bsetup\b)[^>]*>[\s\S]*?^<\/script>\s*/m
  source = source.replace(metadata, '')
  const start = source.indexOf('<template>') + '<template>'.length
  const end = source.lastIndexOf('</template>')
  const example = source.slice(start, end).replace(/^  /gm, '').trim()
  const style = "import '@puniyu/design/style.css'"
  if (!/^import\s+['"]@puniyu\/design\/style\.css['"]/m.test(source)) {
    const setup = /^<script\b[^>]*\bsetup\b[^>]*>/m
    source = setup.test(source)
      ? source.replace(setup, `$&\n${style}`)
      : `<script setup>\n${style}\n</script>\n\n${source}`
  }
  return { example, source }
}
