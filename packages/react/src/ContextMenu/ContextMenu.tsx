import { useLayoutEffect, useId, useState, type MouseEvent, type PointerEvent, type ReactNode, useRef, type KeyboardEvent } from 'react'
import { useFloating } from '../overlay/useFloating'

export function PContextMenu(props: {
  children: ReactNode
  disabled?: boolean
  items: readonly { label: string, value: string, disabled?: boolean }[]
  onSelect?: (value: string) => void
}) {
  const { items, onSelect, disabled } = props
  const id = useId()
  const trigger = useRef<HTMLSpanElement>(null)
  const point = useRef<HTMLSpanElement>(null)
  const panel = useRef<HTMLDivElement>(null)
  const timer = useRef<number>(undefined)
  const [open, setOpen] = useState(false)
  useFloating(point, panel, open, setOpen)
  useLayoutEffect(() => {
    if (disabled) setOpen(false)
    return cancel
  }, [disabled])
  function close() {
    setOpen(false)
    trigger.current?.focus()
  }
  function cancel() {
    clearTimeout(timer.current)
  }
  function show(x: number, y: number) {
    cancel()
    if (props.disabled || !point.current) return
    Object.assign(point.current.style, { left: x + 'px', top: y + 'px' })
    move('Home')
  }
  function press(event: PointerEvent) {
    cancel()
    if (event.pointerType !== 'touch' || props.disabled) return
    const { clientX, clientY } = event
    timer.current = window.setTimeout(() => show(clientX, clientY), 500)
  }
  function context(event: MouseEvent) {
    if (props.disabled) return
    event.preventDefault()
    show(event.clientX, event.clientY)
  }
  function activate() {
    const rect = trigger.current!.getBoundingClientRect()
    show(rect.left, rect.bottom)
  }
  function keyboard(event: KeyboardEvent) {
    if (props.disabled || event.nativeEvent.isComposing || event.defaultPrevented) return
    if (['ContextMenu', 'Enter', ' '].includes(event.key) || (event.shiftKey && event.key === 'F10')) {
      event.preventDefault()
      activate()
    }
  }
  const initial = useRef('Home')
  function move(key: string) {
    const menu = panel.current
    if (!menu) {
      initial.current = key
      setOpen(true)
      return
    }
    const buttons = Array.from(menu.querySelectorAll<HTMLButtonElement>('button:enabled'))
    const index = buttons.findIndex(item => item === menu.ownerDocument.activeElement)
    const last = buttons.length - 1
    let next = 0
    if (key === 'End') next = last
    if (key === 'ArrowUp') next = index <= 0 ? last : index - 1
    if (key === 'ArrowDown') next = index === last ? 0 : index + 1
    const target = buttons[next] ?? menu
    target.focus()
  }
  useLayoutEffect(() => { if (open) move(initial.current) }, [open])
  function navigate(event: KeyboardEvent) {
    if (event.defaultPrevented || event.nativeEvent.isComposing || props.disabled) return
    if (event.key === 'Tab' && open) close()
    else if (['ArrowUp', 'ArrowDown', 'Home', 'End'].includes(event.key)) {
      event.preventDefault()
      move(event.key)
    }
  }
  return <>
    <span ref={trigger} className="p-context-trigger" id={`${id}-trigger`} role="button" tabIndex={disabled ? -1 : 0}
      aria-disabled={disabled} aria-haspopup="menu" aria-expanded={open} aria-controls={open ? id : undefined}
      onClick={event => { if (!event.detail) activate() }} onKeyDown={keyboard} onContextMenu={context} onPointerDown={press} onPointerMove={cancel}
      onPointerLeave={cancel} onPointerCancel={cancel} onPointerUp={cancel}>
      {props.children}
      <span ref={point} className="p-context-point" tabIndex={-1} onFocus={() => trigger.current?.focus()} />
    </span>
    {open && <div id={id} ref={panel} popover="manual" className="p-context-menu" role="menu"
      aria-labelledby={`${id}-trigger`} tabIndex={-1} onKeyDown={navigate}>
      {items.map(item => <button key={item.value} type="button" role="menuitem" tabIndex={-1}
        disabled={item.disabled} onClick={() => { close(); onSelect?.(item.value) }}>{item.label}</button>)}
    </div>}
  </>
}
