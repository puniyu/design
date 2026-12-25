import { useImperativeHandle, useLayoutEffect, useRef } from 'react'
import type { ComponentPropsWithRef } from 'react'
import { type Sized, classes } from '../controlProps'

type TextareaProps = ComponentPropsWithRef<'textarea'> & Sized & {
  autosize?: boolean | { minRows?: number, maxRows?: number }
}

function resize(el: HTMLTextAreaElement, autosize: TextareaProps['autosize']) {
  if (!autosize) {
    el.style.removeProperty('--p-textarea-height')
    return
  }
  const { minRows, maxRows } = typeof autosize === 'object' ? autosize : {}
  const min = Math.max(1, minRows ?? el.rows)
  const max = Math.max(min, maxRows ?? Infinity)
  const style = getComputedStyle(el)
  const line = parseFloat(style.lineHeight)
  const padding = parseFloat(style.paddingTop) + parseFloat(style.paddingBottom)
  const border = parseFloat(style.borderTopWidth) + parseFloat(style.borderBottomWidth)
  const top = el.scrollTop
  const overflow = el.style.overflowY
  el.style.overflowY = 'hidden'
  el.style.setProperty('--p-textarea-height', '0px')
  const height = Math.min(max * line + padding, Math.max(min * line + padding, el.scrollHeight))
  el.style.setProperty('--p-textarea-height', `${height + border}px`)
  el.style.overflowY = overflow
  el.scrollTop = top
}

export function PTextarea({ ref, size = 'md', autosize, className, onInput, ...props }: TextareaProps) {
  const textarea = useRef<HTMLTextAreaElement>(null)
  useImperativeHandle(ref, () => textarea.current!, [])
  useLayoutEffect(() => {
    if (textarea.current) resize(textarea.current, autosize)
  })
  useLayoutEffect(() => {
    const el = textarea.current
    if (!el || !autosize || typeof ResizeObserver === 'undefined') return
    let width = el.offsetWidth
    let frame = 0
    const observer = new ResizeObserver(() => {
      if (el.offsetWidth === width) return
      width = el.offsetWidth
      cancelAnimationFrame(frame)
      frame = requestAnimationFrame(() => resize(el, autosize))
    })
    observer.observe(el, { box: 'border-box' })
    return () => {
      observer.disconnect()
      if (frame) cancelAnimationFrame(frame)
    }
  }, [autosize])
  return <textarea {...props} ref={textarea} className={classes('p-textarea', className)} data-size={size}
    data-autosize={autosize ? '' : undefined} onInput={event => {
      if (autosize) resize(event.currentTarget, autosize)
      onInput?.(event)
    }} />
}
