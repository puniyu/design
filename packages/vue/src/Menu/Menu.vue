<script setup lang="ts" generic="T extends string | number">
import { useI18n } from '../i18n'
import { useTemplateRef } from 'vue'
import MenuList, { type MenuItem } from './MenuList.vue'

const { t } = useI18n()
const { items, label } = defineProps<{
  items: readonly MenuItem<T>[]
  label?: string
}>()
const model = defineModel<T>({ required: true })
const nav = useTemplateRef<HTMLElement>('nav')

function navigate(event: KeyboardEvent) {
  if (event.altKey || event.ctrlKey || event.metaKey || !(event.target instanceof HTMLElement)) return
  const entries = Array.from(nav.value!.querySelectorAll<HTMLElement>('button:enabled, a[href]'))
  const current = event.target
  const index = entries.indexOf(current)
  if (index < 0) return
  let target: HTMLElement | undefined | null
  switch (event.key) {
    case 'Home': target = entries[0]; break
    case 'End': target = entries.at(-1); break
    case 'ArrowDown': target = entries[index + 1] ?? entries[0]; break
    case 'ArrowUp': target = entries.at(index - 1); break
    case 'ArrowRight':
      if (current.ariaExpanded === 'false') current.click()
      else if (current.ariaExpanded === 'true') target = current.nextElementSibling?.querySelector('button:enabled, a[href]')
      break
    case 'ArrowLeft':
      if (current.ariaExpanded === 'true') current.click()
      else target = current.closest('ul')?.parentElement?.querySelector(':scope > button')
      break
    default: return
  }
  event.preventDefault()
  target?.focus()
}
</script>

<template>
  <nav ref="nav" class="p-menu" :aria-label="label ?? t('navigation.menu')" @keydown="navigate">
    <MenuList v-model="model" :items />
  </nav>
</template>
