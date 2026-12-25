<script setup lang="ts">
import { useTemplateRef } from 'vue'

const { size = 'md' } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
}>()

const model = defineModel<number>({ default: 50 })
const input = useTemplateRef<HTMLInputElement>('input')

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <input ref="input" v-model.number="model" type="range" class="p-slider" :data-size="size" />
</template>
