import { useId, useRef, useState, type ComponentPropsWithoutRef, type FocusEvent } from 'react'
import { PButton } from '../Button/Button'
import { useFloating } from './useFloating'

export type ButtonProps = ComponentPropsWithoutRef<typeof PButton>

export function usePopup(placement: 'top' | 'bottom-start' = 'bottom-start') {
  const id = useId()
  const trigger = useRef<HTMLButtonElement>(null)
  const panel = useRef<HTMLDivElement>(null)
  const [open, setOpen] = useState(false)
  useFloating(trigger, panel, open, setOpen, placement)
  function close() {
    setOpen(false)
    trigger.current?.focus()
  }
  function dismiss(event: FocusEvent) {
    const next = event.relatedTarget
    if (next instanceof Node && (trigger.current?.contains(next) || panel.current?.contains(next))) return
    setOpen(false)
  }
  const button = { ref: trigger, 'aria-expanded': open, 'aria-controls': open ? id : undefined }
  return { id, trigger, panel, open, setOpen, close, dismiss, button }
}
