<script setup lang="ts">
import { useI18n } from '../i18n'
import { computed } from 'vue'

const { t } = useI18n()
const { axis = 'horizontal', min = 0, max = 100, label } = defineProps<{
  axis?: 'horizontal' | 'vertical'
  min?: number
  max?: number
  label?: string
}>()

const model = defineModel<number>({ required: true })
const vertical = computed(() => axis === 'vertical')
const lower = computed(() => Math.max(0, Math.min(100, Number.isNaN(min) ? 0 : min)))
const upper = computed(() => Math.max(lower.value, Math.min(100, Number.isNaN(max) ? 100 : max)))
const clamp = (next: number) => Math.max(lower.value, Math.min(upper.value, next || 0))
const position = computed(() => clamp(model.value))
let drag = { origin: 0, position: 0, length: 0 }

function update(next: number) {
  const bounded = clamp(next)
  if (bounded !== position.value) model.value = bounded
}

function start(event: PointerEvent) {
  if (!event.isPrimary || event.button !== 0) return
  const handle = event.currentTarget as HTMLElement
  const dimension = vertical.value ? 'height' : 'width'
  const length = handle.parentElement!.getBoundingClientRect()[dimension] - handle.getBoundingClientRect()[dimension]
  if (length <= 0) return
  handle.setPointerCapture(event.pointerId)
  drag = { origin: vertical.value ? event.clientY : event.clientX, position: position.value, length }
}

function move(event: PointerEvent) {
  if (!event.isPrimary || !(event.currentTarget as HTMLElement).hasPointerCapture(event.pointerId)) return
  const { origin, position, length } = drag
  update(position + Math.round(((vertical.value ? event.clientY : event.clientX) - origin) * 100 / length))
}

function keydown(event: KeyboardEvent) {
  if (event.altKey || event.ctrlKey || event.metaKey) return
  const { key } = event
  if (key === 'Home') update(lower.value)
  else if (key === 'End') update(upper.value)
  else if (key === (vertical.value ? 'ArrowUp' : 'ArrowLeft')) update(position.value - 1)
  else if (key === (vertical.value ? 'ArrowDown' : 'ArrowRight')) update(position.value + 1)
  else return
  event.preventDefault()
}
</script>

<template>
  <div class="p-splitter" :data-axis="axis">
    <div class="p-splitter__pane" :style="{ flexGrow: position }"><slot name="first" /></div>
    <div class="p-splitter__handle" role="separator" tabindex="0" :aria-label="label ?? t('navigation.splitter')"
      :aria-orientation="vertical ? 'horizontal' : 'vertical'" :aria-valuemin="lower" :aria-valuemax="upper"
      :aria-valuenow="position" :aria-valuetext="position + '%'"
      @pointerdown="start" @pointermove="move" @keydown="keydown" />
    <div class="p-splitter__pane" :style="{ flexGrow: 100 - position }"><slot name="second" /></div>
  </div>
</template>
