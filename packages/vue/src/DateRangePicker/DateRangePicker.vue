<script setup lang="ts">
import { computed, useId } from 'vue'
import PButton from '../Button/Button.vue'
import PDatePicker from '../DatePicker/DatePicker.vue'

const { size = 'md', min = '0001-01-01', max = '9999-12-31', disabled, readonly,
  startLabel = '开始日期', endLabel = '结束日期', clearLabel = '清空' } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
  min?: string
  max?: string
  disabled?: boolean
  readonly?: boolean
  startLabel?: string
  endLabel?: string
  clearLabel?: string
}>()
const model = defineModel<[string, string]>({ default: () => ['', ''] })
const id = useId()
function valid(value: string, min: string, max: string) {
  if (!value) return true
  const date = new Date(value)
  return /^\d{4}-\d{2}-\d{2}$/.test(value) && value >= min && value <= max &&
    Number.isFinite(date.getTime()) && date.toISOString().startsWith(value)
}
const error = computed(() => {
  const [start, end] = model.value
  if (min > max || !valid(start, min, max) || !valid(end, min, max)) return `请选择 ${min} 至 ${max} 之间的日期`
  return end && start > end ? '结束日期不能早于开始日期' : ''
})
function update(next: [string, string]) {
  if (!disabled && !readonly) model.value = next
}
</script>

<template>
  <div class="p-date-range-picker" role="group" :aria-label="startLabel + ' – ' + endLabel">
    <label v-for="(label, i) in [startLabel, endLabel]" :key="i">
      {{ label }}
      <PDatePicker :model-value="model[i]" :size="size" :min="min" :max="max" :disabled="disabled"
        :readonly="readonly" :aria-invalid="!!error" :aria-describedby="error ? id : undefined"
        @update:model-value="update(i ? [model[0], $event] : [$event, model[1]])" />
    </label>
    <PButton variant="secondary" :size="size" :disabled="disabled || readonly || !model.some(Boolean)"
      @click="update(['', ''])">{{ clearLabel }}</PButton>
    <span :id="id" role="status">{{ error }}</span>
  </div>
</template>
