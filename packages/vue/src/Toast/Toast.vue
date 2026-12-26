<script setup lang="ts">
import { onBeforeUnmount, onMounted, shallowRef } from 'vue'
import PAlert from '../Alert/Alert.vue'
import PButton from '../Button/Button.vue'
import { useI18n } from '../i18n'
import { registerToastHost, type ToastOptions } from './toast'

type Notice = {
  message: string
  type: ToastOptions['type']
  duration: number
  target: HTMLElement
}

const { t } = useI18n()
const current = shallowRef<Notice>()
const queue: Notice[] = []
let unregister: (() => void) | undefined
let timer: number | undefined
let remaining = 0
let started = 0
let hovered = false
let focused = false

function resume() {
  if (hovered || focused || timer !== undefined || !current.value || current.value.duration <= 0) return
  started = performance.now()
  timer = window.setTimeout(dismiss, remaining)
}

function pause() {
  if (timer === undefined) return
  window.clearTimeout(timer)
  timer = undefined
  remaining -= performance.now() - started
}

function clear() {
  pause()
  current.value?.target.removeEventListener('close', clear)
  current.value = undefined
  queue.length = 0
  hovered = focused = false
}

function dismiss() {
  pause()
  const next = queue.shift()
  if (!next) return clear()
  current.value = next
  remaining = current.value.duration
  resume()
}

onMounted(() => {
  unregister = registerToastHost((message, { type, duration = 3000 }) => {
    const target = document.activeElement?.closest<HTMLDialogElement>('dialog[open]') ?? document.body
    if (current.value && current.value.target !== target) clear()
    queue.push({ message, type, duration, target })
    if (!current.value) {
      if (target instanceof HTMLDialogElement) target.addEventListener('close', clear)
      dismiss()
    }
  })
})

onBeforeUnmount(() => {
  unregister?.()
  clear()
})
</script>

<template>
  <Teleport v-if="current" :to="current.target">
    <div class="p-toast" @mouseenter="hovered = true; pause()" @mouseleave="hovered = false; resume()"
      @focusin="focused = true; pause()" @focusout="focused = false; resume()">
      <PAlert :type="current.type">{{ current.message }}</PAlert>
      <PButton variant="ghost" size="sm" :aria-label="t('overlay.closeToast')" @click="dismiss">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
          <path d="M6 6l12 12M18 6 6 18" />
        </svg>
      </PButton>
    </div>
  </Teleport>
</template>
