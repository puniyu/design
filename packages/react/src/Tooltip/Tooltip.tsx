import { useEffect, useRef } from 'react'
import { PButton } from '../Button/Button'
import { type ButtonProps, usePopup } from '../overlay/usePopup'

export function PTooltip({ content, onMouseEnter, onMouseLeave, onFocus, onBlur, ...props }: ButtonProps & { content: string }) {
  const { id, trigger, panel, open, setOpen } = usePopup('top')
  const focused = useRef(false)
  const timer = useRef<number | undefined>(undefined)
  useEffect(() => () => window.clearTimeout(timer.current), [])
  function enter() {
    window.clearTimeout(timer.current)
    setOpen(true)
  }
  function leave() {
    window.clearTimeout(timer.current)
    timer.current = window.setTimeout(() => {
      if (!focused.current) setOpen(false)
    }, 150)
  }
  return <>
    <PButton {...props} ref={trigger} aria-describedby={id}
      onMouseEnter={event => { enter(); onMouseEnter?.(event) }}
      onMouseLeave={event => { leave(); onMouseLeave?.(event) }}
      onFocus={event => { focused.current = true; setOpen(true); onFocus?.(event) }}
      onBlur={event => {
        focused.current = false
        if (!event.currentTarget.matches(':hover') && !panel.current?.matches(':hover')) setOpen(false)
        onBlur?.(event)
      }} />
    {open ? <div id={id} ref={panel} popover="manual" role="tooltip" className="p-tooltip"
      onMouseEnter={enter} onMouseLeave={leave}>{content}</div>
      : <span id={id} hidden>{content}</span>}
  </>
}
