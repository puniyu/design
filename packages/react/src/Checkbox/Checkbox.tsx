import { useImperativeHandle, useLayoutEffect, useRef } from 'react'
import { type ChoiceProps } from '../controlProps'

export function PCheckbox({ ref, size = 'md', indeterminate = false, onChange, children, ...props }:
  ChoiceProps & { indeterminate?: boolean }) {
  const input = useRef<HTMLInputElement>(null)
  useImperativeHandle(ref, () => input.current!, [])
  useLayoutEffect(() => {
    if (input.current) input.current.indeterminate = indeterminate
  })
  return <label className="p-checkbox" data-size={size}>
    <input {...props} ref={input} type="checkbox" onChange={event => {
      onChange?.(event)
      event.currentTarget.indeterminate = indeterminate
    }} />{children}
  </label>
}
