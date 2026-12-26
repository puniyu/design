<script setup lang="ts">
import { computed, onUnmounted, ref, useTemplateRef, watch } from 'vue'
import { t } from '@/locale'

const props = defineProps<{ short: string, full: string }>()
const full = ref(false)
const snippet = computed(() => full.value ? props.full : props.short)
const code = useTemplateRef('code')
const copied = ref(false)
let timer: number
let request = 0
function clear() {
  request++
  window.clearTimeout(timer)
  copied.value = false
}
onUnmounted(clear)
watch(snippet, clear)

async function copy() {
  clear()
  const id = request
  try {
    await navigator.clipboard.writeText(snippet.value)
    if (id !== request) return
    copied.value = true
    timer = window.setTimeout(clear, 2400)
  } catch {
    if (id === request && code.value) window.getSelection()?.selectAllChildren(code.value)
  }
}
</script>

<template>
  <div class="snippet">
    <div class="row">
      <div class="modes" role="group" :aria-label="t('exampleFormat')">
        <button type="button" class="tool" :aria-pressed="!full" @click="full = false">{{ t('template') }}</button>
        <button type="button" class="tool" :aria-pressed="full" @click="full = true">{{ t('fullExample') }}</button>
      </div>
      <button type="button" class="tool" aria-live="polite" @click="copy">
        <svg viewBox="0 0 24 24" aria-hidden="true">
          <rect x="8" y="8" width="12" height="13" rx="2" /><path d="M5 16H4V3h12v2" />
        </svg>
        {{ t(copied ? 'copied' : 'copyCode') }}
      </button>
    </div>
    <pre><code ref="code">{{ snippet }}</code></pre>
  </div>
</template>

<style scoped>
.modes { flex-wrap: wrap; }
</style>
