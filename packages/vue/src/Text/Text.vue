<script setup lang="ts">
import { ref, watch } from 'vue'
import { useI18n } from '../i18n'

const { t } = useI18n()
const { variant = 'body', lines = 0, copyable = false } = defineProps<{
  variant?: 'body' | 'compact' | 'control' | 'caption' | 'code'
  lines?: number
  copyable?: boolean
}>()
const content = ref<HTMLElement>()
const expanded = ref(false)
const feedback = ref<'' | 'display.copying' | 'common.copied' | 'common.copyFailed'>('')
watch(() => lines, () => expanded.value = false)

async function copy() {
  if (feedback.value === 'display.copying') return
  const value = content.value?.textContent ?? ''
  feedback.value = 'display.copying'
  try {
    await navigator.clipboard.writeText(value)
    feedback.value = 'common.copied'
  } catch {
    feedback.value = 'common.copyFailed'
  }
}
</script>

<template>
  <span class="p-text" :data-variant="variant" :data-limited="lines > 0 || undefined">
    <component :is="variant === 'code' ? 'code' : 'span'" ref="content" class="p-text__value" :style="lines > 0 && !expanded ? { WebkitLineClamp: lines } : undefined"><slot /></component>
    <button v-if="lines > 0" type="button" :aria-expanded="expanded" @click="expanded = !expanded">{{ t(expanded ? 'common.collapse' : 'common.expand') }}</button>
    <button v-if="copyable" type="button" :aria-disabled="feedback === 'display.copying'" @click="copy">{{ t('common.copy') }}</button>
    <span v-if="copyable" role="status">{{ feedback && t(feedback) }}</span>
  </span>
</template>
