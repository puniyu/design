<script setup lang="ts">
import { computed, nextTick, ref, useId, useTemplateRef } from 'vue'
import PButton from '../Button/Button.vue'
import { useFloating } from '../overlay/useFloating'

defineOptions({ inheritAttrs: false })
const id = useId()
const open = ref(false)
const button = useTemplateRef<InstanceType<typeof PButton>>('button')
const trigger = computed<HTMLElement | null>(() => button.value?.$el ?? null)
const panel = useTemplateRef<HTMLElement>('panel')
useFloating(trigger, panel, open)

async function toggle(event: MouseEvent) {
  open.value = !open.value
  if (!open.value || event.detail !== 0) return
  await nextTick()
  const element = panel.value
  if (!element) return
  const controls = element.querySelectorAll<HTMLElement>(
    'button, input, select, textarea, a[href], [tabindex], [contenteditable="true"]',
  )
  const first = Array.from(controls).find(node =>
    node.tabIndex >= 0 && !node.matches(':disabled, [inert], [inert] *') &&
    node.getClientRects().length && getComputedStyle(node).visibility === 'visible',
  )
  const target = first ?? element
  target.focus({ preventScroll: true })
}

function dismiss(event: FocusEvent) {
  const next = event.relatedTarget
  if (next instanceof Node && (trigger.value?.contains(next) || panel.value?.contains(next))) return
  open.value = false
}

function close() {
  open.value = false
  trigger.value?.focus()
}
</script>

<template>
  <PButton v-bind="$attrs" ref="button" :aria-expanded="open" :aria-controls="open ? id : undefined"
    @mousedown="open && $event.preventDefault()" @click="toggle" @focusout="dismiss">
    <slot name="trigger" />
  </PButton>
  <div v-if="open" :id ref="panel" v-bind="{ popover: 'manual' }" class="p-popover"
    tabindex="-1" @focusout="dismiss">
    <slot :close />
  </div>
</template>

<style lang="scss" src="./style.scss"></style>
