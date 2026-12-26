<script setup lang="ts" generic="T extends string | number">
import { useI18n } from '../i18n'
import { computed, useId } from 'vue'

const { t } = useI18n()
const { items, label } = defineProps<{
  items: readonly { label: string; value: NoInfer<T>; disabled?: boolean }[]
  label?: string
}>()
const model = defineModel<T>({ required: true })
const id = useId()
const enabled = computed(() => items.filter(item => !item.disabled))
const active = computed(() => enabled.value.find(item => item.value === model.value) ?? enabled.value[0])

function tabId(value: T) {
  return `${id}-${typeof value}-${encodeURIComponent(value)}`
}

function navigate(event: KeyboardEvent) {
  if (event.altKey || event.ctrlKey || event.metaKey) return
  const tabs = enabled.value
  const target = event.target
  if (!(target instanceof HTMLButtonElement)) return
  const index = tabs.findIndex(item => tabId(item.value) === target.id)
  if (index < 0) return
  const last = tabs.length - 1
  let next: number
  switch (event.key) {
    case 'ArrowLeft': next = index === 0 ? last : index - 1; break
    case 'ArrowRight': next = index === last ? 0 : index + 1; break
    case 'Home': next = 0; break
    case 'End': next = last; break
    default: return
  }
  event.preventDefault()
  const item = tabs[next]
  if (!item) return
  model.value = item.value
  document.getElementById(tabId(item.value))?.focus()
}
</script>

<template>
  <div class="p-tabs">
    <div role="tablist" :aria-label="label ?? t('navigation.tabs')" @keydown="navigate">
      <button
        v-for="item in items"
        :id="tabId(item.value)"
        :key="item.value"
        type="button"
        role="tab"
        data-size="md"
        :disabled="item.disabled"
        :aria-selected="item === active"
        :aria-controls="'panel-' + tabId(item.value)"
        :tabindex="item === active ? 0 : -1"
        @click="model = item.value"
      >
        {{ item.label }}
      </button>
    </div>
    <div
      v-for="item in items"
      :id="'panel-' + tabId(item.value)"
      :key="item.value"
      role="tabpanel"
      :aria-labelledby="tabId(item.value)"
      :hidden="item !== active"
      tabindex="0"
    >
      <slot v-if="item === active" :item />
    </div>
  </div>
</template>
