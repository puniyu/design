<script setup lang="ts" generic="V extends Values, T extends { label: string, values: Values }">
import { computed, inject, ref, type Component, type VNode } from 'vue'
import {
  attributes, composeSource, escapeMarkup, reactTemplate,
  componentNameKey, examplesKey, frameworkKey,
  controlDefaults, normalizeControls, type Control, type Values,
} from './definePlayground'
import { nshSnippets, nshTokens } from './nsh'
import { flutterSnippets, flutterTokens } from './flutter'
import { demo, locale, t } from '@/locale'
import { translateDemoCode } from '@/i18n/demo'
import Api from './Api.vue'
import Code from './Code.vue'
import Controls from './Controls.vue'

const { raw, values: external, tokens, variant = 'default', component, controls = {}, props, content, text, textLabel, presets, example, source, setupCode, imports, onReset } = defineProps<{
  raw?: boolean
  tokens?: Record<string, string>
  variant?: string
  values?: V
  component?: Component
  controls?: Record<string, Control>
  props?: Values
  content?: string | ((values: Values) => string)
  text?: string
  textLabel?: string
  presets?: readonly T[]
  previewPresets?: boolean
  example?: string
  source?: string
  setupCode?: string
  imports?: string[]
  onReset?: () => void
}>()
const slots = defineSlots<{
  default?(): VNode[]
  controls?(): VNode[]
  presets?(): VNode[]
  preset?(props: { preset: T }): VNode[]
}>()
const componentName = inject(componentNameKey)!
function modelFor(key: string, fallback: Values[string]) {
  return computed({
    get: () => values.value[key] ?? fallback,
    set: value => update({ ...values.value, [key]: value }),
  })
}

const fields = computed(() => normalizeControls(controls, props).map(field => ({ ...field, model: modelFor(field.key, field.value) })))
const generated = computed(() => text !== undefined || fields.value.length > 0)

const defaults = (): Values => controlDefaults(fields.value, text)

const emit = defineEmits<{ 'update:values': [values: V] }>()
const local = ref(defaults())
const values = computed<Values>(() => external ?? local.value)
const slotText = modelFor('text', text ?? '')
const label = computed(() => {
  if (text !== undefined) return String(slotText.value)
  return typeof content === 'function' ? content(values.value) : content
})
const bindings = computed(() => ({
  ...props,
  ...Object.fromEntries(fields.value.map(({ key, model }) => [key, model.value])),
}))

const framework = inject(frameworkKey)!
const examples = inject(examplesKey)!
const selected = computed(() => {
  const blocks = examples.value[framework.value]
  const code = translateDemoCode(blocks?.[variant] ?? blocks?.default ?? '', locale.value)
  const attrs = Object.entries(bindings.value).map(([key, value]) => ` ${key}={${JSON.stringify(value)}}`).join('')
  const replacements: Record<string, string> = framework.value === 'nsh'
    ? { ...tokens, ...nshTokens({ ...bindings.value, ...values.value }, label.value ?? String(values.value.text ?? '')) }
    : framework.value === 'flutter'
      ? { attrs, ...flutterTokens(bindings.value, values.value, label.value ?? '', tokens) }
      : { attrs, text: JSON.stringify(label.value ?? ''), ...tokens }
  return code.replace(/%%((?:nsh:|case:|dart:|enum:)?[\w-]+)%%/g, (match, key) => Object.hasOwn(replacements, key) ? replacements[key]!
    : framework.value === 'flutter' && key.startsWith('dart:') ? 'null' : match)
})

function update(next: Values) {
  if (external) emit('update:values', { ...external, ...next })
  else local.value = next
}

function presetBindings({ text, ...props }: Values) {
  return props
}

function reset() {
  update(defaults())
  onReset?.()
}

function markup() {
  const name = imports?.[0] ?? componentName.value
  const attrs = attributes(bindings.value, defaults())
  const content = label.value ?? slots.default?.().map(node => node.children).join('')
  return content !== undefined ? `<${name}${attrs}>${escapeMarkup(content)}</${name}>` : `<${name}${attrs} />`
}

function withLocaleSetup(source: string) {
  if (!source || locale.value === 'zh-CN') return source
  const setup = framework.value === 'vue'
    ? `<!-- ${t('beforeMount')}
import { createI18n } from '@puniyu/design/vue'
app.use(createI18n({ locale: '${locale.value}' }))
-->`
    : `/* ${t('wrapApp')}
import { I18nProvider } from '@puniyu/design/react'
<I18nProvider locale="${locale.value}"><App /></I18nProvider>
*/`
  return setup + '\n\n' + source
}

function snippets() {
  if (framework.value !== 'vue') {
    const full = selected.value
    if (framework.value === 'flutter') return flutterSnippets(full)
    if (framework.value === 'nsh') return nshSnippets(full)
    const short = framework.value === 'react' ? reactTemplate(full) : full
    return { short: short || full, full: withLocaleSetup(full) }
  }
  if (raw) return {
    short: translateDemoCode(example ?? '', locale.value),
    full: withLocaleSetup(translateDemoCode(source ?? '', locale.value)),
  }
  const short = example ?? (component ? markup() : '')
  return { short, full: withLocaleSetup(source ?? composeSource(short, imports ?? [componentName.value], setupCode)) }
}
</script>

<template>
  <div class="panel" :class="{ 'preview-only': !generated && !$slots.controls }">
    <section class="live" :aria-label="t('preview')">
      <div class="canvas">
        <div class="row caption">
          <h2>{{ t('preview') }}</h2>
        </div>
        <div class="stage">
          <component :is="component" v-if="component" v-bind="bindings">
            <template v-if="label !== undefined" #default>{{ label }}</template>
            <template v-else-if="$slots.default" #default><slot /></template>
          </component>
          <slot v-else />
        </div>
      </div>
      <Code v-bind="snippets()" />
    </section>
    <Controls v-if="generated || $slots.controls" v-model="slotText" :fields="fields" :text="text" :text-label="textLabel ?? t('text')" :reset="generated || onReset ? reset : undefined">
      <slot name="controls" />
    </Controls>
  </div>
  <Api />
  <section v-if="presets?.length || $slots.presets" class="examples">
    <h2>{{ t('presets') }}</h2>
    <div class="presets">
      <slot name="presets" />
      <button v-for="(preset, index) in presets" :key="index" class="tool" type="button" @click="update({ ...defaults(), ...preset.values })">
        <slot name="preset" :preset>
          <component v-if="previewPresets && component" :is="component" v-bind="presetBindings(preset.values)">{{ demo(preset.label) }}</component>
          <template v-else>{{ demo(preset.label) }}</template>
        </slot>
      </button>
    </div>
  </section>
</template>
