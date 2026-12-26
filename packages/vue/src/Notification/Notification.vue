<script setup lang="ts">
import { ref, watchPostEffect } from 'vue'
import PButton from '../Button/Button.vue'
import { useI18n } from '../i18n'

const { t } = useI18n()
const { title, duration = 0 } = defineProps<{ title: string; duration?: number }>()
const emit = defineEmits<{ close: [] }>()
const closed = ref(false)
const hovered = ref(false)
const focused = ref(false)

function close() {
  if (closed.value) return
  closed.value = true
  emit('close')
}

let previous: number | undefined
let remaining = 0
watchPostEffect(cleanup => {
  if (duration !== previous) {
    previous = duration
    remaining = duration
  }
  if (closed.value || duration <= 0 || hovered.value || focused.value) return
  const started = performance.now()
  const timer = window.setTimeout(close, remaining)
  cleanup(() => {
    window.clearTimeout(timer)
    remaining -= performance.now() - started
  })
})
</script>

<template>
  <div v-if="!closed" class="p-notification" @mouseenter="hovered = true" @mouseleave="hovered = false"
    @focusin="focused = true" @focusout="focused = false">
    <div>
      <div role="status">
        <strong>{{ title }}</strong>
        <div><slot /></div>
      </div>
      <div v-if="$slots.action" class="p-notification__action"><slot name="action" /></div>
    </div>
    <PButton variant="ghost" :aria-label="t('overlay.closeNotification')" @click="close">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
        <path d="M6 6l12 12M18 6 6 18" />
      </svg>
    </PButton>
  </div>
</template>
