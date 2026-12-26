<script setup lang="ts" generic="T extends string | number">
import { useI18n } from '../i18n'
import { computed } from 'vue'

const { t } = useI18n()
const { items, label } = defineProps<{
  items: readonly { label: string; value: NoInfer<T>; disabled?: boolean }[]
  label?: string
}>()
const model = defineModel<T>({ required: true })
const current = computed(() => items.findIndex(item => item.value === model.value))

function navigate(event: KeyboardEvent) {
  if (event.altKey || event.ctrlKey || event.metaKey) return
  if (!(event.currentTarget instanceof HTMLElement)) return
  const buttons = Array.from(event.currentTarget.querySelectorAll<HTMLButtonElement>(':scope > li > button:enabled'))
  const index = buttons.indexOf(event.target as HTMLButtonElement)
  if (index < 0) return
  const last = buttons.length - 1
  let next: number
  switch (event.key) {
    case 'ArrowLeft':
    case 'ArrowUp': next = index === 0 ? last : index - 1; break
    case 'ArrowRight':
    case 'ArrowDown': next = index === last ? 0 : index + 1; break
    case 'Home': next = 0; break
    case 'End': next = last; break
    default: return
  }
  event.preventDefault()
  buttons[next]?.focus()
  buttons[next]?.click()
}
</script>

<template>
  <ol class="p-steps" :aria-label="label ?? t('navigation.steps')" @keydown="navigate">
    <li v-for="(item, index) in items" :key="item.value">
      <button
        type="button"
        :disabled="item.disabled"
        :aria-current="index === current ? 'step' : undefined"
        :data-finished="index < current || undefined"
        @click="model = item.value"
      >
        <span>{{ index < current ? '✓' : index + 1 }}</span>
        <slot :item :index>{{ item.label }}</slot>
      </button>
    </li>
  </ol>
</template>
