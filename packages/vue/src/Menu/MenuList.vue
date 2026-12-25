<script lang="ts">
export interface MenuItem<T extends string | number> {
  label: string
  value: T
  href?: string
  disabled?: boolean
  children?: readonly MenuItem<T>[]
}
</script>

<script setup lang="ts" generic="T extends string | number">
import { reactive, watch } from 'vue'

const { items } = defineProps<{ items: readonly MenuItem<T>[] }>()
const model = defineModel<T>({ required: true })
const expanded = reactive(new Set<string | number>())

function containsSelection(item: MenuItem<T>): boolean {
  return item.children?.length ? item.children.some(containsSelection) : item.value === model.value
}

watch([() => items, model], () => {
  for (const item of items) {
    if (item.children?.some(containsSelection)) expanded.add(item.value)
  }
}, { immediate: true })

function activate(item: MenuItem<T>) {
  if (!item.children?.length) model.value = item.value
  else if (!expanded.delete(item.value)) expanded.add(item.value)
}
</script>

<template>
  <ul>
    <li v-for="item in items" :key="item.value">
      <a v-if="item.href && !item.disabled && !item.children?.length" :href="item.href"
        :aria-current="model === item.value ? 'page' : undefined" @click="activate(item)">{{ item.label }}</a>
      <button v-else type="button" :disabled="item.disabled"
        :aria-current="!item.children?.length && model === item.value ? 'page' : undefined"
        :aria-expanded="item.children?.length ? !item.disabled && expanded.has(item.value) : undefined"
        @click="activate(item)">{{ item.label }}</button>
      <MenuList v-if="item.children?.length && !item.disabled && expanded.has(item.value)"
        v-model="model" :items="item.children" />
    </li>
  </ul>
</template>
