<script setup lang="ts">
import { computed, nextTick, ref, useId, useTemplateRef, watch } from 'vue'
import { useI18n } from '../i18n'
import { cronPresets, describeCron, detectPrecision, editField, modes, optionLabel, preview, toggleValue, type Draft } from './expression'
import PButton from '../Button/Button.vue'
import PCheckbox from '../Checkbox/Checkbox.vue'
import { useFloating } from '../overlay/useFloating'
import PInput from '../Input/Input.vue'

const { precision, size = 'md', disabled, readonly, label: customLabel } = defineProps<{
  precision?: 'minute' | 'second'
  size?: 'sm' | 'md' | 'lg'
  disabled?: boolean
  readonly?: boolean
  label?: string
}>()
const model = defineModel<string>({
  default: (props: Record<string, unknown>) => props.precision === 'second' ? '0 0 9 * * *' : '0 9 * * *',
})
const { t } = useI18n()
const label = computed(() => customLabel ?? t('cron.label'))
const id = useId()
const detected = computed<'minute' | 'second'>(previous => detectPrecision(model.value, previous))
const format = computed(() => {
  const inferred = detected.value
  return precision ?? inferred
})
const description = computed(() => describeCron(model.value, format.value, precision === undefined, t))
const composing = ref(false)
const locked = computed(() => disabled || readonly || composing.value)
const draft = ref<Draft>()
const selected = computed(() => new Set(draft.value?.selected))
const result = computed(() => draft.value && preview(model.value, draft.value, t))
const panel = useTemplateRef('panel')
const visible = ref(false)
const button = useTemplateRef<InstanceType<typeof PButton>>('button')
const trigger = computed<HTMLElement | null>(() => button.value?.$el ?? null)
const popup = useTemplateRef<HTMLElement>('popup')
useFloating(trigger, popup, visible)
watch([model, () => precision, locked], () => { visible.value = false })
watch(visible, async shown => {
  if (!shown) {
    draft.value = undefined
    return
  }
  await nextTick()
  popup.value?.querySelector<HTMLButtonElement>('button:enabled')?.focus({ preventScroll: true })
})

function dismiss(event: FocusEvent) {
  const next = event.relatedTarget
  if (next instanceof Node && (trigger.value?.contains(next) || popup.value?.contains(next))) return
  visible.value = false
}

function open(field: Draft['field']) {
  if (draft.value?.field.name === field.name) {
    draft.value = undefined
    return
  }
  draft.value = editField(field)
  nextTick(() => panel.value?.focus())
}

function close() {
  visible.value = false
  trigger.value?.focus()
}

function change(value: string) {
  if (visible.value) close()
  model.value = value
}

function apply() {
  const next = result.value
  if (!next || next.error || locked.value) return
  close()
  if (next.expression !== model.value) model.value = next.expression
}
</script>

<template>
  <div class="p-cron p-form-item">
    <label :for="id">{{ label }}</label>
    <PInput :id :model-value="model" @update:model-value="change"
      @compositionstart="composing = true" @compositionend="composing = false" :size :disabled :readonly :spellcheck="false"
      :aria-invalid="!!description.error" :aria-describedby="`${id}-error`">
      <template #suffix>
        <PButton ref="button" class="p-cron-trigger" :size variant="ghost" :disabled="locked"
          :aria-label="t('cron.select', { label })" aria-haspopup="dialog" :aria-expanded="visible"
          :aria-controls="visible ? `${id}-popup` : undefined" @click="visible = !visible" @focusout="dismiss">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true">
            <circle cx="12" cy="12" r="9" /><path d="M12 7v5l3 2" />
          </svg>
        </PButton>
      </template>
    </PInput>
    <span :id="`${id}-error`" class="p-form-item-description" role="status"
      :data-error="!!description.error">{{ description.error }}</span>
    <div v-if="visible" ref="popup" :id="`${id}-popup`" v-bind="{ popover: 'manual' }" class="p-popover p-cron-popup"
      role="dialog" tabindex="-1" :aria-label="t('cron.select', { label })" :aria-describedby="`${id}-hint`" @focusout="dismiss">
      <span :id="`${id}-hint`" class="p-form-item-description">{{ description.hint }}</span>
      <div class="p-cron-overview">
        <span>{{ format === 'second' ? t('cron.secondPrecision') : t('cron.minutePrecision') }}</span>
        <span>{{ description.summary }}</span>
      </div>
      <div class="p-cron-fields" role="group" :aria-label="t('cron.fields', { label })">
        <PButton v-for="field in description.fields" :key="field.name" :size :disabled="locked || !description.editable"
          :variant="draft?.field.name === field.name ? 'primary' : 'secondary'" :aria-expanded="draft?.field.name === field.name"
          :aria-controls="draft?.field.name === field.name ? `${id}-editor` : undefined"
          :aria-invalid="!!field.error" @click="open(field)">
          <span>{{ t(field.name) }}</span><code>{{ field.token || '—' }}</code>
        </PButton>
      </div>
      <div v-if="draft && result" :id="`${id}-editor`" ref="panel" class="p-cron-editor" tabindex="-1"
        role="group" :aria-label="t('cron.edit', { name: t(draft.field.name) })">
        <strong>{{ t('cron.edit', { name: t(draft.field.name) }) }}</strong>
        <div class="p-cron-row" role="group" :aria-label="t('cron.mode')">
          <PButton v-for="mode in modes" :key="mode" :size :variant="draft.mode === mode ? 'primary' : 'secondary'"
            :aria-pressed="draft.mode === mode" @click="draft.mode = mode">{{ t(mode) }}</PButton>
        </div>
        <PCheckbox v-if="draft.mode === 'cron.interval'" :size v-model="draft.bounded">{{ t('cron.bounded') }}</PCheckbox>
        <div v-if="result.controls.length" class="p-cron-row">
          <label v-for="{ key, label: title, options } in result.controls" :key="key">{{ title }}
            <select v-model="draft[key]" class="p-input" :data-size="size">
              <option v-for="n in options" :key="n" :value="n">{{ key === 'step' ? n : optionLabel(draft.field, n, t) }}</option>
            </select>
          </label>
        </div>
        <div v-if="draft.mode === 'cron.multiple'" class="p-cron-row" role="group" :aria-label="t('cron.multiLabel', { name: t(draft.field.name) })">
          <PButton v-for="n in draft.values" :key="n" :size :variant="selected.has(n) ? 'primary' : 'secondary'"
            :aria-pressed="selected.has(n)" @click="draft.selected = toggleValue(draft.selected, n)">
            {{ optionLabel(draft.field, n, t) }}
          </PButton>
        </div>
        <div role="status">{{ t('cron.preview') }} <code>{{ result.expression }}</code><div v-if="result.error">{{ result.error }}</div></div>
        <div class="p-cron-row">
          <PButton :size :disabled="!!result.error" @click="apply">{{ t('common.apply') }}</PButton>
          <PButton :size variant="secondary" @click="close">{{ t('common.cancel') }}</PButton>
        </div>
      </div>
      <div class="p-cron-presets" role="group" :aria-label="t('cron.presets', { label })">
        <PButton v-for="[title, value] in cronPresets" :key="title" variant="secondary" :size
          :disabled="locked" @click="change(format === 'second' ? `0 ${value}` : value)">{{ t(title) }}</PButton>
      </div>
    </div>
  </div>
</template>
