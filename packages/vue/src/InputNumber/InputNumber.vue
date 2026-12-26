<script setup lang="ts">
import { useTemplateRef } from 'vue'
import { restoreValue } from '../Input/restoreValue'

const { size = 'md' } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
}>()

const model = defineModel<number | null>({ default: null })
const restore = restoreValue(model)
const input = useTemplateRef<HTMLInputElement>('input')

function update(event: Event) {
  const field = event.currentTarget as HTMLInputElement
  const next = Number.isNaN(field.valueAsNumber) ? null : field.valueAsNumber
  if (next !== model.value) model.value = next
  restore(event)
}

function commit(event: Event) {
  const field = event.currentTarget as HTMLInputElement
  if (field.readOnly || field.matches(':disabled') || (event instanceof KeyboardEvent && event.isComposing)) return
  if (field.validity.rangeUnderflow) field.value = field.min
  else if (field.validity.rangeOverflow) field.value = field.max
  update(event)
}

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <input ref="input" :value="model" type="number" class="p-input-number" :data-size="size"
    @input="update" @change="commit" @keydown.enter="commit" />
</template>
