import { type ReactNode } from 'react'

export function focusable(element: HTMLElement) {
  return Array.from(element.querySelectorAll<HTMLElement>(
    'button, input, select, textarea, a[href], [tabindex], [contenteditable="true"]',
  )).filter(node => node.tabIndex >= 0 && !node.matches(':disabled, [inert], [inert] *') &&
    node.getClientRects().length && getComputedStyle(node).visibility === 'visible')
}

export type Content = ReactNode | ((close: () => void) => ReactNode)
export function renderContent(content: Content, close: () => void) {
  return typeof content === 'function' ? content(close) : content
}
