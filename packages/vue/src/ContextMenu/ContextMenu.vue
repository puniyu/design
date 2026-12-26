<script setup lang="ts">
import { onUnmounted, watch, nextTick, ref, useId, useTemplateRef } from 'vue'
import { useFloating } from '../overlay/useFloating'

defineOptions({ inheritAttrs: false })
const id = useId()
const open = ref(false)
const trigger = useTemplateRef<HTMLElement>('trigger')
const point = useTemplateRef<HTMLElement>('point')
const timer = ref<number>()
const panel = useTemplateRef<HTMLElement>('panel')
const props = defineProps<{ disabled?: boolean; items: readonly { label: string; value: string; disabled?: boolean }[] }>()
const emit = defineEmits<{ select: [value: string] }>()
useFloating(point, panel, open)
onUnmounted(cancel)
watch(() => props.disabled, disabled => { if (disabled) { cancel(); open.value = false } })

async function move(key: string) {
  open.value = true
  await nextTick()
  const menu = panel.value
  if (!menu) return
  const buttons = Array.from(menu.querySelectorAll<HTMLButtonElement>('button:enabled'))
  const index = buttons.findIndex(item => item === document.activeElement)
  const last = buttons.length - 1
  let next = 0
  if (key === 'End') next = last
  if (key === 'ArrowUp') next = index <= 0 ? last : index - 1
  if (key === 'ArrowDown') next = index === last ? 0 : index + 1
  const target = buttons[next] ?? menu
  target.focus()
}

function cancel() {
  clearTimeout(timer.value)
}
function show(x: number, y: number) {
  cancel()
  if (props.disabled || !point.value) return
  Object.assign(point.value.style, { left: x + 'px', top: y + 'px' })
  move('Home')
}
function press(event: PointerEvent) {
  cancel()
  if (event.pointerType !== 'touch' || props.disabled) return
  const { clientX, clientY } = event
  timer.value = window.setTimeout(() => show(clientX, clientY), 500)
}
function context(event: MouseEvent) {
  if (props.disabled) return
  event.preventDefault()
  show(event.clientX, event.clientY)
}
function activate() {
  const rect = trigger.value!.getBoundingClientRect()
  show(rect.left, rect.bottom)
}
function keyboard(event: KeyboardEvent) {
  if (props.disabled || event.isComposing || event.defaultPrevented) return
  if (['ContextMenu', 'Enter', ' '].includes(event.key) || (event.shiftKey && event.key === 'F10')) {
    event.preventDefault()
    activate()
  }
}
function navigate(event: KeyboardEvent) {
  if (event.defaultPrevented || event.isComposing || trigger.value?.ariaDisabled === 'true') return
  if (event.key === 'Tab' && open.value) {
    trigger.value?.focus()
    open.value = false
  } else if (['ArrowUp', 'ArrowDown', 'Home', 'End'].includes(event.key)) {
    event.preventDefault()
    move(event.key)
  }
}

function select(value: string) {
  open.value = false
  trigger.value?.focus()
  emit('select', value)
}
</script>

<template>
  <span v-bind="$attrs" :id="`${id}-trigger`" ref="trigger" class="p-context-trigger" role="button"
    :tabindex="disabled ? -1 : 0" :aria-disabled="disabled" aria-haspopup="menu" :aria-expanded="open"
    :aria-controls="open ? id : undefined" @click="$event.detail === 0 && activate()" @keydown="keyboard" @contextmenu="context" @pointerdown="press"
    @pointermove="cancel" @pointerup="cancel" @pointercancel="cancel" @pointerleave="cancel">
    <slot />
    <span ref="point" class="p-context-point" tabindex="-1" @focus="trigger?.focus()" />
  </span>
  <div v-if="open" :id ref="panel" v-bind="{ popover: 'manual' }" class="p-context-menu" role="menu" :aria-labelledby="`${id}-trigger`"
    tabindex="-1" @keydown="navigate">
    <button v-for="item in items" :key="item.value" type="button" role="menuitem" tabindex="-1"
      :disabled="item.disabled" @click="select(item.value)">
      {{ item.label }}
    </button>
  </div>
</template>
