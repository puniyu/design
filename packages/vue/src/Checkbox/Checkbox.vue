<script setup lang="ts" generic="T extends boolean | (string | number)[]">
import { nextTick, useTemplateRef } from 'vue'

defineOptions({ inheritAttrs: false })

const { size = 'md', indeterminate = false } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
  indeterminate?: boolean
}>()

const model = defineModel<T>({ required: true })
const input = useTemplateRef<HTMLInputElement>('input')

async function syncChecked() {
  await nextTick()
  if (!input.value) return
  input.value.checked = Array.isArray(model.value)
    ? model.value.some(item => String(item) === input.value?.value)
    : model.value
  input.value.indeterminate = indeterminate
}

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <label class="p-checkbox" :data-size="size">
    <input ref="input" v-bind="$attrs" v-model="model" @change="syncChecked" type="checkbox" :indeterminate />
    <slot />
  </label>
</template>
