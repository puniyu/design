import { type ReactNode } from 'react'

export function focusable(element: HTMLElement) {
  return Array.from(element.querySelectorAll<HTMLElement>(
    'button, input, select, textarea, a[href], [tabindex], [contenteditable="true"]',
  )).filter(node => node.tabIndex >= 0 && !node.matches(':disabled, [inert], [inert] *') &&
    node.getClientRects().length && getComputedStyle(node).visibility === 'visible')
}

export function showDialog(element: HTMLDialogElement) {
  const doc = element.ownerDocument
  const opener = doc.activeElement
  const controls = focusable(opener?.closest<HTMLElement>('dialog:modal') ?? doc.body)
  const index = controls.findIndex(node => node === opener)
  element.showModal()
  return () => {
    if (index < 0 || (doc.activeElement !== doc.body && !element.contains(doc.activeElement))) return
    for (const candidate of [controls[index + 1], controls[index - 1]]) {
      candidate?.focus({ preventScroll: true })
      if (doc.activeElement !== doc.body) break
    }
  }
}

export type Content = ReactNode | ((close: () => void) => ReactNode)
export function renderContent(content: Content, close: () => void) {
  return typeof content === 'function' ? content(close) : content
}
