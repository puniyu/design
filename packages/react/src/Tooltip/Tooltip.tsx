import { useRef } from 'react'
import { PButton } from '../Button/Button'
import { type ButtonProps, usePopup } from '../overlay/usePopup'

export function PTooltip({ content, onMouseEnter, onMouseLeave, onFocus, onBlur, ...props }: ButtonProps & { content: string }) {
  const { id, trigger, panel, open, setOpen } = usePopup('top')
  const hovered = useRef(false)
  const focused = useRef(false)
  return <>
    <PButton {...props} ref={trigger} aria-describedby={id}
      onMouseEnter={event => { hovered.current = true; setOpen(true); onMouseEnter?.(event) }}
      onMouseLeave={event => { hovered.current = false; if (!focused.current) setOpen(false); onMouseLeave?.(event) }}
      onFocus={event => { focused.current = true; setOpen(true); onFocus?.(event) }}
      onBlur={event => { focused.current = false; if (!hovered.current) setOpen(false); onBlur?.(event) }} />
    {open ? <div id={id} ref={panel} popover="manual" role="tooltip" className="p-tooltip">{content}</div>
      : <span id={id} hidden>{content}</span>}
  </>
}
