<script setup lang="ts">
import { computed, onUnmounted, ref, useTemplateRef, watch } from 'vue'

import { composeSource } from './codegen'

const { example, imports, setupCode, source } = defineProps<{
  example: string
  source?: string
  imports: string[]
  setupCode?: string
}>()
const full = ref(false)
const snippet = computed(() => {
  if (!full.value) return example
  return source ?? composeSource(example, imports, setupCode)
})

const code = useTemplateRef('code')
const feedback = ref('')
let timer: number
onUnmounted(() => window.clearTimeout(timer))
watch(snippet, () => {
  window.clearTimeout(timer)
  feedback.value = ''
})

async function copy() {
  const text = snippet.value
  try {
    await navigator.clipboard.writeText(text)
    if (!code.value || text !== snippet.value) return
    feedback.value = '已复制'
  } catch {
    if (!code.value || text !== snippet.value) return
    window.getSelection()?.selectAllChildren(code.value)
    feedback.value = '请手动复制'
  }
  window.clearTimeout(timer)
  timer = window.setTimeout(() => feedback.value = '', 2400)
}
</script>

<template>
  <div class="snippet">
    <div class="row">
      <div class="modes" role="group" aria-label="Vue 示例格式">
        <button type="button" class="tool" :aria-pressed="!full" @click="full = false">模板</button>
        <button type="button" class="tool" :aria-pressed="full" @click="full = true">完整示例</button>
      </div>
      <button type="button" class="tool" aria-live="polite" @click="copy">
        <svg viewBox="0 0 24 24" aria-hidden="true">
          <rect x="8" y="8" width="12" height="13" rx="2" /><path d="M5 16H4V3h12v2" />
        </svg>
        {{ feedback || '复制代码' }}
      </button>
    </div>
    <pre><code ref="code">{{ snippet }}</code></pre>
  </div>
</template>
