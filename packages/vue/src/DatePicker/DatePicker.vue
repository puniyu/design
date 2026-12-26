<script setup lang="ts">
import { useTemplateRef } from 'vue'
import { restoreValue } from '../Input/restoreValue'
import PickerIndicator from '../Input/PickerIndicator.vue'

defineOptions({ inheritAttrs: false })

const { size = 'md' } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
}>()

const model = defineModel<string>({ default: '' })
const restore = restoreValue(model)
const input = useTemplateRef<HTMLInputElement>('input')

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <span class="p-picker-wrap" :data-size="size">
    <input ref="input" v-bind="$attrs" v-model="model" @input="restore" type="date" class="p-date-picker" :data-size="size" />
    <PickerIndicator type="date" />
  </span>
</template>
