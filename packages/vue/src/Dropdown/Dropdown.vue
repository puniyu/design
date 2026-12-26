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
defineProps<{ items: readonly { label: string; value: string; disabled?: boolean }[] }>()
const emit = defineEmits<{ select: [value: string] }>()
useFloating(trigger, panel, open)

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

function toggle(event: MouseEvent) {
  if (event.defaultPrevented) return
  if (open.value) open.value = false
  else move('Home')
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
  <PButton v-bind="$attrs" :id="`${id}-trigger`" ref="button" aria-haspopup="menu" :aria-expanded="open"
    :aria-controls="open ? id : undefined" @keydown="navigate" @click="toggle">
    <slot />
  </PButton>
  <div v-if="open" :id ref="panel" v-bind="{ popover: 'manual' }" class="p-dropdown" role="menu" :aria-labelledby="`${id}-trigger`"
    tabindex="-1" @keydown="navigate">
    <button v-for="item in items" :key="item.value" type="button" role="menuitem" tabindex="-1"
      :disabled="item.disabled" @click="select(item.value)">
      {{ item.label }}
    </button>
  </div>
</template>
