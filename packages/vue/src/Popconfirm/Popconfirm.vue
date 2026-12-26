<script setup lang="ts">
import { computed, nextTick, ref, useId, useTemplateRef } from 'vue'
import PButton from '../Button/Button.vue'
import { useFloating } from '../overlay/useFloating'

defineOptions({ inheritAttrs: false })
const { title, confirmText = '确认', cancelText = '取消' } = defineProps<{
  title: string
  confirmText?: string
  cancelText?: string
}>()
const emit = defineEmits<{ confirm: []; cancel: [] }>()
const id = useId()
const open = ref(false)
const button = useTemplateRef<InstanceType<typeof PButton>>('button')
const trigger = computed<HTMLElement | null>(() => button.value?.$el ?? null)
const panel = useTemplateRef<HTMLElement>('panel')
const cancel = useTemplateRef<InstanceType<typeof PButton>>('cancel')
useFloating(trigger, panel, open)

async function toggle(event: MouseEvent) {
  if (event.defaultPrevented) return
  open.value = !open.value
  await nextTick()
  cancel.value?.$el.focus({ preventScroll: true })
}

function dismiss(event: FocusEvent) {
  const next = event.relatedTarget
  if (next instanceof Node && (trigger.value?.contains(next) || panel.value?.contains(next))) return
  open.value = false
}

function finish(confirmed: boolean) {
  open.value = false
  trigger.value?.focus()
  if (confirmed) emit('confirm')
  else emit('cancel')
}
</script>

<template>
  <PButton v-bind="$attrs" ref="button" aria-haspopup="dialog" :aria-expanded="open"
    :aria-controls="open ? id : undefined" @mousedown="open && $event.preventDefault()"
    @click="toggle" @focusout="dismiss">
    <slot />
  </PButton>
  <div v-if="open" :id ref="panel" v-bind="{ popover: 'manual' }" class="p-popconfirm"
    role="dialog" :aria-labelledby="id + '-title'" @focusout="dismiss">
    <strong :id="id + '-title'">{{ title }}</strong>
    <div @mousedown.prevent>
      <PButton ref="cancel" size="sm" variant="secondary" @click="finish(false)">{{ cancelText }}</PButton>
      <PButton size="sm" @click="finish(true)">{{ confirmText }}</PButton>
    </div>
  </div>
</template>
