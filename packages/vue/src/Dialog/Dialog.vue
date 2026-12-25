<script setup lang="ts">
import { onBeforeUnmount, useId, useTemplateRef, watch, watchPostEffect } from 'vue'
import PButton from '../Button/Button.vue'

const { beforeClose } = defineProps<{
  title: string
  beforeClose?: () => boolean | void | Promise<boolean | void>
}>()
const open = defineModel<boolean>({ required: true })
const dialog = useTemplateRef<HTMLDialogElement>('dialog')
const titleId = useId()

watchPostEffect(() => {
  const element = dialog.value
  if (!element || element.open === open.value) return
  if (open.value) element.showModal()
  else element.close()
})

let pending: symbol | undefined
watch(open, () => { pending = undefined }, { flush: 'sync' })
onBeforeUnmount(() => {
  pending = undefined
  dialog.value?.close()
})

async function close() {
  if (!open.value || pending) return
  const request = Symbol()
  pending = request
  try {
    let result = beforeClose?.()
    if (typeof result === 'object') result = await result
    if (result === false) return
    if (pending === request) open.value = false
  } catch {
    return
  } finally {
    if (pending === request) pending = undefined
  }
}

defineExpose({ close })

function onSubmit(event: SubmitEvent) {
  const form = event.target
  if (event.defaultPrevented || !(form instanceof HTMLFormElement) || form.closest('dialog') !== dialog.value) return
  const method = event.submitter?.getAttribute('formmethod') ?? form.method
  if (method.toLowerCase() !== 'dialog') return
  event.preventDefault()
  close()
}

function onKeydown(event: KeyboardEvent) {
  const element = dialog.value
  if (!element || event.defaultPrevented || event.isComposing) return
  if (!(event.target instanceof Element) || event.target.closest('dialog') !== element) return
  if (event.key === 'Escape' && beforeClose) {
    event.preventDefault()
    close()
    return
  }
  if (event.key !== 'Tab') return
  const controls = Array.from(element.querySelectorAll<HTMLElement>(
    'button, input, select, textarea, a[href], [tabindex], [contenteditable="true"]',
  )).filter(node =>
    node.tabIndex >= 0 && !node.matches(':disabled, [inert], [inert] *') &&
    node.getClientRects().length && getComputedStyle(node).visibility === 'visible',
  )
  const first = controls[0]
  const last = controls.at(-1)
  const active = element.ownerDocument.activeElement
  if (active === element || active === (event.shiftKey ? first : last)) {
    event.preventDefault()
    const target = event.shiftKey ? last : first
    target?.focus()
  }
}
</script>

<template>
  <dialog ref="dialog" class="p-dialog" :aria-labelledby="titleId" @keydown="onKeydown"
    @submit="onSubmit" @cancel.prevent="close" @close="!dialog?.open && (open = false)">
    <header class="p-dialog-header">
      <h2 :id="titleId">{{ title }}</h2>
      <PButton variant="ghost" aria-label="关闭" @click="close">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
          <path d="M6 6l12 12M18 6 6 18" />
        </svg>
      </PButton>
    </header>
    <slot :close />
    <footer v-if="$slots.footer" class="p-dialog-footer"><slot name="footer" :close /></footer>
  </dialog>
</template>

<style lang="scss" src="./style.scss"></style>
