<script setup lang="ts">
import { useTemplateRef } from 'vue'

const { size = 'md' } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
}>()

const model = defineModel<string>({ default: '#000000' })
const input = useTemplateRef<HTMLInputElement>('input')

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <input ref="input" v-model="model" type="color" class="p-color-picker" :data-size="size" />
</template>
