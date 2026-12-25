<script setup lang="ts">
import { nextTick, useTemplateRef } from 'vue'

defineOptions({ inheritAttrs: false })

const { size = 'md' } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
}>()

const model = defineModel<boolean>({ required: true })
const input = useTemplateRef<HTMLInputElement>('input')

async function syncChecked() {
  await nextTick()
  if (!input.value) return
  input.value.checked = model.value
}

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <label class="p-switch" :data-size="size">
    <input ref="input" v-bind="$attrs" v-model="model" @change="syncChecked" type="checkbox" role="switch" />
    <slot />
  </label>
</template>
