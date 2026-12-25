<script setup lang="ts">
import { useTemplateRef } from 'vue'

const { size = 'md' } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
}>()

const model = defineModel<string>({ default: '' })
const input = useTemplateRef<HTMLInputElement>('input')

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <input ref="input" v-model="model" type="date" class="p-date-picker" :data-size="size" />
</template>
