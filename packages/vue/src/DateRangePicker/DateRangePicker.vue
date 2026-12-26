<script setup lang="ts">
import { useI18n } from '../i18n'
import { computed, useId } from 'vue'
import PButton from '../Button/Button.vue'
import PDatePicker from '../DatePicker/DatePicker.vue'

const { size = 'md', min = '0001-01-01', max = '9999-12-31', disabled, readonly,
  startLabel: startText, endLabel: endText } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
  min?: string
  max?: string
  disabled?: boolean
  readonly?: boolean
  startLabel?: string
  endLabel?: string
}>()
const model = defineModel<[string, string]>({ default: () => ['', ''] })
const id = useId()
const { t, locale } = useI18n()
function display(value: string) {
  const date = new Date(value)
  return valid(value, '0001-01-01', '9999-12-31') && value
    ? new Intl.DateTimeFormat(locale.value, { timeZone: 'UTC' }).format(date) : value
}
const startLabel = computed(() => startText ?? t('date.start'))
const endLabel = computed(() => endText ?? t('date.end'))
function valid(value: string, min: string, max: string) {
  if (!value) return true
  const date = new Date(value)
  return /^\d{4}-\d{2}-\d{2}$/.test(value) && value >= min && value <= max &&
    Number.isFinite(date.getTime()) && date.toISOString().startsWith(value)
}
const error = computed(() => {
  const [start, end] = model.value
  if (min > max || !valid(start, min, max) || !valid(end, min, max)) return t('date.range', { min: display(min), max: display(max) })
  return end && start > end ? t('date.order') : ''
})
function update(next: [string, string]) {
  if (!disabled && !readonly) model.value = next
}
</script>

<template>
  <div class="p-date-range-picker" role="group" :aria-label="startLabel + ' – ' + endLabel">
    <label v-for="(label, i) in [startLabel, endLabel]" :key="i">
      {{ label }}
      <PDatePicker :aria-label="label" :model-value="model[i]" :size="size" :min="min" :max="max" :disabled="disabled"
        :readonly="readonly" :aria-invalid="!!error" :aria-describedby="error ? id : undefined"
        @update:model-value="update(i ? [model[0], $event] : [$event, model[1]])" />
    </label>
    <PButton variant="secondary" :size="size" :disabled="disabled || readonly || !model.some(Boolean)"
      @click="update(['', ''])">{{ t('common.clear') }}</PButton>
    <span :id="id" role="status">{{ error }}</span>
  </div>
</template>
