<script setup lang="ts">
import { ref, watch } from 'vue'

const { variant = 'body', lines = 0, copyable = false } = defineProps<{
  variant?: 'body' | 'compact' | 'control' | 'caption' | 'code'
  lines?: number
  copyable?: boolean
}>()
const content = ref<HTMLElement>()
const expanded = ref(false)
const feedback = ref('')
watch(() => lines, () => expanded.value = false)

async function copy() {
  if (feedback.value === '复制中') return
  const value = content.value?.textContent ?? ''
  feedback.value = '复制中'
  try {
    await navigator.clipboard.writeText(value)
    feedback.value = '已复制'
  } catch {
    feedback.value = '复制失败'
  }
}
</script>

<template>
  <span class="p-text" :data-variant="variant" :data-limited="lines > 0 || undefined">
    <component :is="variant === 'code' ? 'code' : 'span'" ref="content" class="p-text__value" :style="lines > 0 && !expanded ? { WebkitLineClamp: lines } : undefined"><slot /></component>
    <button v-if="lines > 0" type="button" :aria-expanded="expanded" @click="expanded = !expanded">{{ expanded ? '收起' : '展开' }}</button>
    <button v-if="copyable" type="button" :aria-disabled="feedback === '复制中'" @click="copy">复制</button>
    <span v-if="copyable" role="status">{{ feedback }}</span>
  </span>
</template>
