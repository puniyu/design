import { autoUpdate, computePosition, flip, offset, shift, size, type Placement } from '@floating-ui/dom'
import { toValue, watchPostEffect, type MaybeRefOrGetter, type Ref } from 'vue'

const stack: HTMLElement[] = []

export function useFloating(
  trigger: Ref<HTMLElement | null>,
  panel: Ref<HTMLElement | null>,
  open: Ref<boolean>,
  placement: MaybeRefOrGetter<Placement> = 'bottom-start',
) {
  watchPostEffect(onCleanup => {
    const anchor = trigger.value
    const element = panel.value
    if (!open.value || !anchor || !element) return

    const side = toValue(placement)
    const doc = anchor.ownerDocument
    stack.push(element)
    Object.assign(element.style, { position: 'fixed', inset: 'auto', margin: '0' })
    if (element.showPopover && !element.matches(':popover-open')) element.showPopover()
    const stop = autoUpdate(anchor, element, async () => {
      const { x, y } = await computePosition(anchor, element, {
        strategy: 'fixed',
        placement: side,
        middleware: [
          offset(6), flip({ padding: 8 }), shift({ padding: 8 }),
          size({
            padding: 8,
            apply({ availableWidth, availableHeight, rects }) {
              element.style.setProperty('--p-trigger-width', rects.reference.width + 'px')
              element.style.maxWidth = Math.max(0, availableWidth) + 'px'
              element.style.maxHeight = `min(var(--p-panel-max-height, 100dvh), ${Math.max(0, availableHeight)}px)`
            },
          }),
        ],
      })
      element.style.left = x + 'px'
      element.style.top = y + 'px'
    })

    const outside = (event: PointerEvent) => {
      const path = event.composedPath()
      if (stack.at(-1) === element && !path.includes(anchor) && !path.includes(element)) {
        open.value = false
      }
    }
    const escape = (event: KeyboardEvent) => {
      if (event.key !== 'Escape' || stack.at(-1) !== element || event.isComposing) return
      event.preventDefault()
      event.stopPropagation()
      anchor.focus({ preventScroll: true })
      open.value = false
    }
    doc.addEventListener('pointerdown', outside, true)
    doc.addEventListener('keydown', escape, true)
    onCleanup(() => {
      stop()
      stack.splice(stack.indexOf(element), 1)
      doc.removeEventListener('pointerdown', outside, true)
      doc.removeEventListener('keydown', escape, true)
    })
  })
}
