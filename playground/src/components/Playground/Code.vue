<script setup lang="ts">
import { computed, onUnmounted, ref, useTemplateRef, watch } from 'vue'
import { t } from '@/locale'

const props = defineProps<{ short: string, full: string }>()
const full = ref(false)
const snippet = computed(() => full.value ? props.full : props.short)
const code = useTemplateRef('code')
const feedback = ref('')
let timer: number
let request = 0
function clear() {
  request++
  window.clearTimeout(timer)
  feedback.value = ''
}
onUnmounted(clear)
watch(snippet, clear)

async function copy() {
  clear()
  const id = request
  try {
    await navigator.clipboard.writeText(snippet.value)
    if (id !== request) return
    feedback.value = t('已复制', 'Copied', '已複製', 'コピーしました')
    timer = window.setTimeout(clear, 2400)
  } catch {
    if (id === request && code.value) window.getSelection()?.selectAllChildren(code.value)
  }
}
</script>

<template>
  <div class="snippet">
    <div class="row">
      <div class="modes" role="group" :aria-label="t('示例格式', 'Example format', '範例格式', 'サンプル形式')">
        <button type="button" class="tool" :aria-pressed="!full" @click="full = false">{{ t('模板', 'Template', '範本', 'テンプレート') }}</button>
        <button type="button" class="tool" :aria-pressed="full" @click="full = true">{{ t('完整示例', 'Full example', '完整範例', '完全な例') }}</button>
      </div>
      <button type="button" class="tool" aria-live="polite" @click="copy">
        <svg viewBox="0 0 24 24" aria-hidden="true">
          <rect x="8" y="8" width="12" height="13" rx="2" /><path d="M5 16H4V3h12v2" />
        </svg>
        {{ feedback || t('复制代码', 'Copy code', '複製程式碼', 'コードをコピー') }}
      </button>
    </div>
    <pre><code ref="code">{{ snippet }}</code></pre>
  </div>
</template>

<style scoped>
.modes { flex-wrap: wrap; }
</style>
