<script setup lang="ts" generic="V extends Values, T extends { label: string, values: Values }">
import { computed, inject, nextTick, onMounted, ref, useTemplateRef, type Component, type VNode } from 'vue'
import {
  attributes, composeSource, escapeMarkup, reactTemplate,
  componentNameKey, examplesKey, frameworkKey,
  controlDefaults, normalizeControls, type Control, type Values,
} from './definePlayground'
import { nshSnippets, nshTokens } from './nsh'
import { flutterSnippets, flutterTokens } from './flutter'
import { t } from '@/locale'
import { readShare, sharedValues } from './share'
import Api from './Api.vue'
import Code from './Code.vue'
import Controls from './Controls.vue'

const { values: external, share, tokens, variant = 'default', component, controls = {}, props, content, text, textLabel, presets, example, source, setupCode, imports, onReset } = defineProps<{
  tokens?: Record<string, string>
  variant?: string
  values?: V
  share?: { controls: Record<string, Control>, values: Values, restore: (state: Values) => void }
  component?: Component
  controls?: Record<string, Control>
  props?: Values
  content?: string | ((values: Values) => string)
  text?: string
  textLabel?: string
  onPreviewClick?: (event: MouseEvent) => void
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
  status?(): VNode[]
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
  if (text !== undefined) return String(slotText.value).trim() || text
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
  const code = blocks?.[variant] ?? blocks?.default ?? ''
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

const presetList = useTemplateRef('presetList')
const preset = ref<number>()
const customPresets = new Set(['PButton', 'PTextarea', 'PCheckboxGroup', 'PRadio', 'PRadioGroup', 'PSelect', 'PTreeSelect', 'PCascader', 'PAutocomplete', 'PColorPicker', 'PSegmented', 'PSwitch', 'PButtonGroup'])

function rememberPreset(event: MouseEvent) {
  if (!customPresets.has(componentName.value) || !(event.target instanceof Element)) return
  const button = event.target.closest('button')
  if (button) preset.value = Array.from(presetList.value!.querySelectorAll('button')).indexOf(button)
}

function shareUrl() {
  const url = new URL(location.href)
  const state = sharedValues(fields.value, text, values.value)
  if (share) Object.assign(state, sharedValues(normalizeControls(share.controls), undefined, share.values))
  url.searchParams.set('playground', JSON.stringify({ page: componentName.value, values: state, preset: preset.value }))
  return url.href
}

onMounted(async () => {
  const data = readShare(componentName.value)
  if (!data) return
  if (share) {
    share.restore(sharedValues(normalizeControls(share.controls), undefined, data.values))
    await nextTick()
  } else if (customPresets.has(componentName.value) && typeof data.preset === 'number' && Number.isSafeInteger(data.preset)) {
    await nextTick()
    presetList.value?.querySelectorAll('button')[data.preset]?.click()
    await nextTick()
  }
  const restored = sharedValues(fields.value, text, data.values)
  if (!Object.keys(restored).length) return
  update({ ...values.value, ...restored })
  if (external) {
    await nextTick()
    const current = sharedValues(fields.value, text, data.values)
    if (Object.keys(current).some(key => current[key] !== values.value[key])) update({ ...values.value, ...current })
  }
})

function reset() {
  preset.value = undefined
  update(defaults())
  onReset?.()
}

function markup() {
  const name = imports?.[0] ?? componentName.value
  const attrs = attributes(bindings.value, defaults())
  const content = label.value ?? slots.default?.().map(node => node.children).join('')
  return content ? `<${name}${attrs}>${escapeMarkup(content)}</${name}>` : `<${name}${attrs} />`
}

function snippets() {
  if (framework.value !== 'vue') {
    const full = selected.value
    if (framework.value === 'flutter') return flutterSnippets(full)
    if (framework.value === 'nsh') return nshSnippets(full)
    const short = framework.value === 'react' ? reactTemplate(full) : full
    return { short: short || full, full }
  }
  const short = example ?? (component ? markup() : '')
  return { short, full: source ?? composeSource(short, imports ?? [componentName.value], setupCode) }
}
</script>

<template>
  <div class="panel" :class="{ 'preview-only': !generated && !$slots.controls }">
    <section class="live" :aria-label="t('预览', 'Preview', '預覽', 'プレビュー')">
      <div class="canvas">
        <div class="row caption">
          <h2>{{ t('预览', 'Preview', '預覽', 'プレビュー') }}</h2>
          <slot name="status" />
        </div>
        <div class="stage">
          <component :is="component" v-if="component" v-bind="bindings" :onClick="onPreviewClick">
            <template v-if="label !== undefined" #default>{{ label }}</template>
            <template v-else-if="$slots.default" #default><slot /></template>
          </component>
          <slot v-else />
        </div>
      </div>
      <Code v-bind="snippets()" :share-url="shareUrl" />
    </section>
    <Controls v-if="generated || $slots.controls" v-model="slotText" :fields="fields" :text="text" :text-label="textLabel ?? t('文字', 'Text', '文字', 'テキスト')" :reset="generated || onReset ? reset : undefined">
      <slot name="controls" />
    </Controls>
  </div>
  <Api />
  <section v-if="presets?.length || $slots.presets" class="examples">
    <h2>{{ t('常用示例', 'Presets', '常用範例', 'プリセット') }}</h2>
    <div ref="presetList" class="presets" @click="rememberPreset">
      <slot name="presets" />
      <button v-for="preset in presets" :key="preset.label" class="tool" type="button" @click="update({ ...defaults(), ...preset.values })">
        <slot name="preset" :preset>
          <component v-if="previewPresets && component" :is="component" v-bind="presetBindings(preset.values)">{{ preset.label }}</component>
          <template v-else>{{ preset.label }}</template>
        </slot>
      </button>
    </div>
  </section>
</template>
