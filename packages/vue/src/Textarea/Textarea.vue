<script setup lang="ts">
import { onBeforeUnmount, onMounted, onUpdated, useTemplateRef } from 'vue'
import { restoreValue } from '../Input/restoreValue'

const { size = 'md', autosize } = defineProps<{
  autosize?: boolean | { minRows?: number, maxRows?: number }
  size?: 'sm' | 'md' | 'lg'
}>()

const model = defineModel<string>({ default: '' })
const restore = restoreValue(model)
const textarea = useTemplateRef<HTMLTextAreaElement>('textarea')

let observer: ResizeObserver | undefined
let frame = 0

function resize() {
  const el = textarea.value
  if (!el || !autosize) return
  const { minRows, maxRows } = typeof autosize === 'object' ? autosize : {}
  const min = Math.max(1, minRows ?? el.rows)
  const max = Math.max(min, maxRows ?? Infinity)
  const style = getComputedStyle(el)
  const line = parseFloat(style.lineHeight)
  const padding = parseFloat(style.paddingTop) + parseFloat(style.paddingBottom)
  const border = parseFloat(style.borderTopWidth) + parseFloat(style.borderBottomWidth)
  const top = el.scrollTop
  const overflow = el.style.overflowY
  el.style.overflowY = 'hidden'
  el.style.setProperty('--p-textarea-height', '0px')
  const height = Math.min(max * line + padding, Math.max(min * line + padding, el.scrollHeight))
  el.style.setProperty('--p-textarea-height', `${height + border}px`)
  el.style.overflowY = overflow
  el.scrollTop = top
}

onMounted(() => {
  resize()
  if (typeof ResizeObserver === 'undefined' || !textarea.value) return
  let width = textarea.value.offsetWidth
  observer = new ResizeObserver(() => {
    const el = textarea.value
    if (!el || el.offsetWidth === width) return
    width = el.offsetWidth
    cancelAnimationFrame(frame)
    frame = requestAnimationFrame(resize)
  })
  observer.observe(textarea.value, { box: 'border-box' })
})

onUpdated(resize)
onBeforeUnmount(() => {
  observer?.disconnect()
  if (frame) cancelAnimationFrame(frame)
})

defineExpose({ focus: () => textarea.value?.focus() })
</script>

<template>
  <textarea ref="textarea" v-model="model" class="p-textarea" :data-size="size"
    :data-autosize="autosize ? '' : undefined" @input="restore($event).then(resize)" />
</template>
