import { useLayoutEffect, useRef, type KeyboardEvent } from 'react'
import { PButton } from '../Button/Button'
import { type ButtonProps, usePopup } from '../overlay/usePopup'

export function PDropdown({ items, onSelect, onClick, onKeyDown, ...props }: Omit<ButtonProps, 'onSelect'> & {
  items: readonly { label: string, value: string, disabled?: boolean }[]
  onSelect?: (value: string) => void
}) {
  const { id, panel, open, setOpen, close, button } = usePopup()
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
    if (event.defaultPrevented || event.nativeEvent.isComposing || props.loading || props.disabled) return
    if (event.key === 'Tab' && open) close()
    else if (['ArrowUp', 'ArrowDown', 'Home', 'End'].includes(event.key)) {
      event.preventDefault()
      move(event.key)
    }
  }
  return <>
    <PButton {...props} {...button} id={`${id}-trigger`} aria-haspopup="menu"
      onKeyDown={event => { onKeyDown?.(event); navigate(event) }} onClick={event => {
        onClick?.(event)
        if (event.defaultPrevented) return
        if (open) setOpen(false)
        else move('Home')
      }} />
    {open && <div id={id} ref={panel} popover="manual" className="p-dropdown" role="menu"
      aria-labelledby={`${id}-trigger`} tabIndex={-1} onKeyDown={navigate}>
      {items.map(item => <button key={item.value} type="button" role="menuitem" tabIndex={-1}
        disabled={item.disabled} onClick={() => { close(); onSelect?.(item.value) }}>{item.label}</button>)}
    </div>}
  </>
}
