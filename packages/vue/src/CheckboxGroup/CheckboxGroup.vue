<script setup lang="ts" generic="T extends string | number">
import PCheckbox from '../Checkbox/Checkbox.vue'

defineProps<{
  items: readonly { value: NoInfer<T>; label: string; disabled?: boolean }[]
  name?: string
  disabled?: boolean
  size?: 'sm' | 'md' | 'lg'
}>()
const model = defineModel<T[]>({ required: true })
</script>

<template>
  <div class="p-checkbox-group" role="group">
    <PCheckbox v-for="item in items" :key="item.value" v-model="model" :value="item.value"
      :name :size :disabled="disabled || item.disabled">
      {{ item.label }}
    </PCheckbox>
  </div>
</template>
