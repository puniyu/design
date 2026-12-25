<script setup lang="ts" generic="T extends string | number">
import { nextTick, useTemplateRef } from 'vue'

defineOptions({ inheritAttrs: false })

const { size = 'md', value } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
  value: NoInfer<T>
}>()

const model = defineModel<T>({ required: true })
const input = useTemplateRef<HTMLInputElement>('input')

async function syncChecked() {
  await nextTick()
  if (!input.value) return
  input.value.checked = model.value === value
}

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <label class="p-radio" :data-size="size">
    <input ref="input" v-bind="$attrs" v-model="model" @change="syncChecked" type="radio" :value />
    <slot />
  </label>
</template>
