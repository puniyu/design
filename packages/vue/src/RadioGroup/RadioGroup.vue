<script setup lang="ts" generic="T extends string | number">
import { nextTick, useId } from 'vue'
import PRadio from '../Radio/Radio.vue'

const { items } = defineProps<{
  items: readonly { value: NoInfer<T>; label: string; disabled?: boolean }[]
  name?: string
  disabled?: boolean
  size?: 'sm' | 'md' | 'lg'
}>()
const model = defineModel<T>({ required: true })
const id = useId()

async function syncSelection(event: Event) {
  const group = event.currentTarget as HTMLElement
  await nextTick()
  const index = items.findIndex(item => item.value === model.value)
  const selected = group.querySelectorAll('input')[index]
  if (selected) selected.checked = true
}
</script>

<template>
  <div class="p-radio-group" role="radiogroup" @change="syncSelection">
    <PRadio v-for="item in items" :key="item.value" v-model="model" :value="item.value"
      :name="name ?? id" :size :disabled="disabled || item.disabled">
      {{ item.label }}
    </PRadio>
  </div>
</template>
