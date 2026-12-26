<script setup lang="ts">
import { useTemplateRef } from 'vue'
import { restoreValue } from '../Input/restoreValue'

const { size = 'md' } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
}>()

const model = defineModel<number>({ default: 50 })
const restore = restoreValue(model)
const input = useTemplateRef<HTMLInputElement>('input')

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <input ref="input" v-model.number="model" @input="restore" type="range" class="p-slider" :data-size="size" />
</template>
