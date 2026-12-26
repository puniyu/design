<script setup lang="ts">
import { computed, nextTick, ref, useId, useTemplateRef } from 'vue'
import { focusable } from '../overlay/focus'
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
  if (event.defaultPrevented) return
  open.value = !open.value
  if (!open.value || event.detail !== 0) return
  await nextTick()
  const element = panel.value
  if (!element) return
  const target = focusable(element)[0] ?? element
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
