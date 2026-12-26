<script setup lang="ts">
import { useI18n } from '../i18n'
import { computed, ref, useId, useTemplateRef, watch, watchPostEffect } from 'vue'
import PTree from '../Tree/Tree.vue'
import { useFloating } from '../overlay/useFloating'

defineOptions({ inheritAttrs: false })
type Value = string | number
type Item = { value: Value, label: string, disabled?: boolean, children?: readonly Item[] }
const { items, disabled, required, label: customLabel, size = 'md' } = defineProps<{
  items: readonly Item[]
  disabled?: boolean
  required?: boolean
  label?: string
  size?: 'sm' | 'md' | 'lg'
  name?: string
  form?: string
}>()
const { t } = useI18n()
const label = computed(() => customLabel ?? t('select.tree'))
const model = defineModel<Value>()
const id = useId()
const trigger = useTemplateRef<HTMLInputElement>('trigger')
const panel = useTemplateRef<HTMLElement>('panel')
const open = ref(false)
const expanded = ref<Value[]>([])
useFloating(trigger, panel, open)

function find(nodes: readonly Item[]): Item | undefined {
  for (const item of nodes) {
    if (item.value === model.value) return item
    const child = item.children && find(item.children)
    if (child) return child
  }
}
const selected = computed(() => model.value === undefined ? undefined : find(items))
watch(() => disabled, () => { open.value = false })
watchPostEffect(() => {
  trigger.value?.setCustomValidity(required && !selected.value ? t('select.required') : '')
  const tree = panel.value?.querySelector<HTMLElement>('[role=tree]')
  if (tree) {
    tree.id = id
    tree.focus()
  }
})

function keydown(event: KeyboardEvent) {
  if (disabled || event.isComposing || !['ArrowDown', 'Enter', ' '].includes(event.key)) return
  event.preventDefault()
  open.value = true
}

function choose(value: Value | undefined) {
  model.value = value
  open.value = false
  trigger.value?.focus()
}

defineExpose({ focus: () => trigger.value?.focus() })
</script>

<template>
  <div class="p-select-wrap" :data-size="size">
    <input ref="trigger" :aria-label="label" :placeholder="t('common.select')" v-bind="$attrs" class="p-select p-tree-select" :data-size="size"
      :disabled="disabled" :form="form" :aria-required="required" :value="selected?.label ?? ''" inputmode="none"
      autocomplete="off" role="combobox" aria-haspopup="tree" :aria-expanded="open" :aria-controls="open ? id : undefined"
      @mousedown="open && $event.preventDefault()" @beforeinput.prevent @click="open = !open" @keydown="keydown" />
    <span aria-hidden="true">▾</span>
    <input v-if="name && selected" type="hidden" :name="name" :form="form" :disabled="disabled || selected.disabled" :value="selected.value" />
    <div v-if="open" ref="panel" class="p-select-panel" v-bind="{ popover: 'manual' }"
      @mousedown.prevent @focusout="open = false">
      <PTree v-model:expanded="expanded" :items="items" :label="label" :model-value="model" @update:model-value="choose" />
    </div>
  </div>
</template>
