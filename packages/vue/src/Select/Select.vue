<script setup lang="ts" generic="T extends string | number | (string | number)[]">
import { useI18n } from '../i18n'
import { computed, nextTick, ref, useId, useTemplateRef, watch, watchEffect } from 'vue'
import { useFloating } from '../overlay/useFloating'

defineOptions({ inheritAttrs: false })

type Option = { label: string, value: string | number, disabled?: boolean }
const { size = 'md', options, searchable, multiple, disabled, required } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
  options?: readonly Option[]
  searchable?: boolean
  multiple?: boolean
  placeholder?: string
  disabled?: boolean
  required?: boolean
  name?: string
  form?: string
}>()
const { t } = useI18n()

const model = defineModel<T>({ required: true })
const select = useTemplateRef<HTMLSelectElement>('select')
const trigger = useTemplateRef<HTMLInputElement>('trigger')
const panel = useTemplateRef<HTMLElement>('panel')
const id = useId()
const open = ref(false)
const query = ref('')
const active = ref(-1)
useFloating(trigger, panel, open)

const values = computed(() => new Set<string | number>(Array.isArray(model.value) ? model.value : [model.value]))
const selected = computed(() => options?.filter(option => values.value.has(option.value)) ?? [])
watchEffect(() => {
  trigger.value?.setCustomValidity(required && !selected.value.length ? t('select.required') : '')
})

const display = computed(() => selected.value.map(option => option.label).join(t('select.separator')))
const filtered = computed(() => {
  const text = query.value.trim().toLowerCase()
  return options?.filter(option => option.label.toLowerCase().includes(text)) ?? []
})

watch([() => disabled, () => !!options, () => searchable, () => multiple], () => { open.value = false })
watch([open, filtered], () => {
  if (!open.value) {
    query.value = ''
    active.value = -1
    nextTick(selectText)
    return
  }
  const current = filtered.value.findIndex(option => !option.disabled && values.value.has(option.value))
  active.value = current >= 0 ? current : filtered.value.findIndex(option => !option.disabled)
}, { flush: 'sync' })
watch([active, filtered], () => {
  panel.value?.children[active.value]?.scrollIntoView({ block: 'nearest' })
}, { flush: 'post' })

async function syncNativeSelection() {
  await nextTick()
  if (!select.value) return
  if (Array.isArray(model.value)) {
    const values = new Set(model.value.map(String))
    for (const option of select.value.options) option.selected = values.has(option.value)
  } else {
    select.value.value = String(model.value)
  }
}

function onInput(event: Event) {
  const input = event.target as HTMLInputElement
  if (!searchable) {
    input.value = display.value
    return
  }
  query.value = input.value
  open.value = true
}

function selectText() {
  const input = trigger.value
  if (searchable && input?.matches(':focus')) input.select()
}

function choose(option: Option) {
  if (option.disabled || disabled) return
  if (multiple) {
    const values = new Set<string | number>(Array.isArray(model.value) ? model.value : [])
    if (!values.delete(option.value)) values.add(option.value)
    model.value = [...values] as T
    query.value = ''
  } else {
    model.value = option.value as T
    open.value = false
  }
}

function clear() {
  const empty: (string | number)[] = []
  model.value = empty as T
  query.value = ''
  trigger.value?.focus()
}

function keydown(event: KeyboardEvent) {
  if (event.isComposing || disabled) return
  const { key } = event
  if (key === 'Tab') open.value = false
  if (key === 'Enter' || (!searchable && key === ' ')) {
    event.preventDefault()
    const option = filtered.value[active.value]
    if (!open.value) open.value = true
    else if (option) choose(option)
  }
  if (key !== 'ArrowDown' && key !== 'ArrowUp') return
  event.preventDefault()
  const direction = key === 'ArrowDown' ? 1 : -1
  if (!open.value) {
    open.value = true
    if (direction === 1 || selected.value.length) return
    active.value = 0
  }
  const count = filtered.value.length
  for (let step = 1; step <= count; step++) {
    const index = (active.value + direction * step + count) % count
    if (!filtered.value[index]?.disabled) {
      active.value = index
      return
    }
  }
  active.value = -1
}

defineExpose({ focus: () => (trigger.value ?? select.value)?.focus() })
</script>

<template>
  <select v-if="!options" ref="select" v-bind="$attrs" v-model="model" @change="syncNativeSelection" class="p-select" :data-size="size"
    :name="name" :form="form" :disabled="disabled" :multiple="multiple" :required="required">
    <slot />
  </select>
  <span v-else class="p-select-wrap" :data-size="size">
    <input ref="trigger" v-bind="$attrs" class="p-select" :data-size="size" role="combobox" autocomplete="off"
      :disabled="disabled" :form="form" :aria-required="required" :inputmode="searchable ? undefined : 'none'"
      :placeholder="open && display ? display : placeholder ?? t(searchable ? 'common.search' : 'common.select')"
      :value="open && searchable ? query : display" :aria-expanded="open" :aria-controls="open ? id : undefined"
      :aria-autocomplete="searchable ? 'list' : 'none'" :aria-activedescendant="open && active >= 0 ? id + '-' + active : undefined"
      @focus="selectText" @click="open = searchable || !open" @keydown="keydown" @blur="open = false"
      @beforeinput="!searchable && $event.preventDefault()" @input="onInput" />
    <button v-if="multiple && selected.length" type="button" :aria-label="t('common.clear')" :disabled="disabled"
      @mousedown.prevent @click.prevent="clear"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18" /></svg></button>
    <span v-else aria-hidden="true"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M6 9l6 6 6-6" /></svg></span>
    <template v-if="name">
      <input v-for="option in selected" :key="option.value" type="hidden" :name="name" :form="form"
        :disabled="disabled || option.disabled" :value="option.value" />
    </template>
    <span v-if="open" :id="id" ref="panel" class="p-select-panel" v-bind="{ popover: 'manual' }" role="listbox"
      :aria-multiselectable="multiple" @mousedown.prevent @click.prevent>
      <span v-for="(option, index) in filtered" :id="id + '-' + index" :key="option.value" role="option"
        :aria-disabled="option.disabled" :aria-selected="values.has(option.value)" :data-active="active === index"
        @click="choose(option)">{{ option.label }}</span>
      <span v-if="!filtered.length" role="status">{{ t(options?.length ? 'select.noMatch' : 'select.noOptions') }}</span>
    </span>
  </span>
</template>
