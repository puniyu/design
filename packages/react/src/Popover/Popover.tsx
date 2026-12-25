import { useLayoutEffect, useRef, type ReactNode } from 'react'
import { PButton } from '../Button/Button'
import { focusable, type Content, renderContent } from '../overlay/content'
import { type ButtonProps, usePopup } from '../overlay/usePopup'

export function PPopover({ trigger, children, onClick, onMouseDown, onBlur, ...props }: Omit<ButtonProps, 'children'> & {
  trigger: ReactNode
  children?: Content
}) {
  const { id, panel, open, setOpen, close, dismiss, button } = usePopup()
  const keyboard = useRef(false)
  useLayoutEffect(() => {
    const element = panel.current
    if (open && keyboard.current && element) (focusable(element)[0] ?? element).focus({ preventScroll: true })
  }, [open])
  return <>
    <PButton {...props} {...button} onMouseDown={event => { onMouseDown?.(event); if (open) event.preventDefault() }}
      onBlur={event => { onBlur?.(event); dismiss(event) }} onClick={event => {
        onClick?.(event)
        keyboard.current = event.detail === 0
        if (!event.defaultPrevented) setOpen(!open)
      }}>{trigger}</PButton>
    {open && <div id={id} ref={panel} popover="manual" className="p-popover" tabIndex={-1} onBlur={dismiss}>
      {renderContent(children, close)}
    </div>}
  </>
}
