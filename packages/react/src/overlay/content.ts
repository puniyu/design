import { type ReactNode } from 'react'

function candidates(element: HTMLElement) {
  return Array.from(element.querySelectorAll<HTMLElement>(
    'button, input, select, textarea, a[href], [tabindex], [contenteditable="true"]',
  ))
}

function isFocusable(node: HTMLElement) {
  return node.tabIndex >= 0 && !node.matches(':disabled, [inert], [inert] *') &&
    node.getClientRects().length && getComputedStyle(node).visibility === 'visible'
}

export function focusable(element: HTMLElement) {
  return candidates(element).filter(isFocusable)
}

export function showDialog(element: HTMLDialogElement) {
  const doc = element.ownerDocument
  const opener = doc.activeElement
  const controls = candidates(opener?.closest<HTMLElement>('dialog:modal') ?? doc.body)
  const index = controls.findIndex(node => node === opener)
  function neighbor(step: number) {
    if (index < 0) return
    for (let i = index + step; i >= 0 && i < controls.length; i += step) {
      const node = controls[i]!
      if (isFocusable(node)) return node
    }
  }
  const fallback = [neighbor(1), neighbor(-1)]
  element.showModal()
  return () => {
    if (index < 0 || (doc.activeElement !== doc.body && !element.contains(doc.activeElement))) return
    for (const candidate of fallback) {
      candidate?.focus({ preventScroll: true })
      if (doc.activeElement !== doc.body) break
    }
  }
}

export type Content = ReactNode | ((close: () => void) => ReactNode)
export function renderContent(content: Content, close: () => void) {
  return typeof content === 'function' ? content(close) : content
}
