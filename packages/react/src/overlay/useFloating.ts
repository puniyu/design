import { autoUpdate, computePosition, flip, offset, shift, size, type Placement } from '@floating-ui/dom'
import { useLayoutEffect, type RefObject } from 'react'

const stack: HTMLElement[] = []

export function useFloating(
  trigger: RefObject<HTMLElement | null>,
  panel: RefObject<HTMLElement | null>,
  open: boolean,
  setOpen: (open: boolean) => void,
  placement: Placement = 'bottom-start',
) {
  useLayoutEffect(() => {
    const anchor = trigger.current
    const element = panel.current
    if (!open || !anchor || !element) return

    const side = placement
    const doc = anchor.ownerDocument
    const dialog = anchor.closest('dialog')
    const onClose = () => {
      if (!dialog?.open) setOpen(false)
    }
    stack.push(element)
    Object.assign(element.style, { position: 'fixed', inset: 'auto', margin: '0' })
    if (element.showPopover && !element.matches(':popover-open')) element.showPopover()
    let disposed = false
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
      if (disposed) return
      element.style.left = x + 'px'
      element.style.top = y + 'px'
    })

    const outside = (event: PointerEvent) => {
      const path = event.composedPath()
      if (!path.includes(anchor) && !path.includes(element)) {
        setOpen(false)
      }
    }
    const escape = (event: KeyboardEvent) => {
      if (event.key !== 'Escape' || event.isComposing || event.defaultPrevented) return
      const modal = event.target instanceof Element ? event.target.closest('dialog:modal') : null
      if (stack.filter(node => node.ownerDocument === doc && node.closest('dialog:modal') === modal).at(-1) !== element) return
      event.preventDefault()
      event.stopPropagation()
      if (element.role !== 'tooltip') anchor.focus({ preventScroll: true })
      setOpen(false)
    }
    dialog?.addEventListener('close', onClose)
    doc.addEventListener('pointerdown', outside, true)
    doc.addEventListener('keydown', escape, true)
    return () => {
      disposed = true
      stop()
      stack.splice(stack.indexOf(element), 1)
      dialog?.removeEventListener('close', onClose)
      doc.removeEventListener('pointerdown', outside, true)
      doc.removeEventListener('keydown', escape, true)
      if (element.hidePopover && element.matches(':popover-open')) element.hidePopover()
    }
  }, [open, trigger, panel, placement, setOpen])
}
