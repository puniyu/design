<script setup lang="ts" generic="T extends string | number">
import PRadioGroup from '../RadioGroup/RadioGroup.vue'

const props = defineProps<{
  items: readonly { value: NoInfer<T>; label: string; disabled?: boolean }[]
  name?: string
  disabled?: boolean
  size?: 'sm' | 'md' | 'lg'
}>()
const model = defineModel<T>({ required: true })
</script>

<template>
  <PRadioGroup v-bind="props" v-model="model" class="p-segmented" />
</template>
