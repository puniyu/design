<script setup lang="ts">
import { useTemplateRef } from 'vue'
import { restoreValue } from '../Input/restoreValue'

const { size = 'md' } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
}>()

const model = defineModel<string>({ default: '#000000' })
const restore = restoreValue(model)
const input = useTemplateRef<HTMLInputElement>('input')

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <input ref="input" v-model="model" @input="restore" type="color" class="p-color-picker" :data-size="size" />
</template>
