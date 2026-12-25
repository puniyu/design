import type { ComponentPropsWithRef } from 'react'
import { type Sized, classes } from '../controlProps'
import { PCheckbox } from '../Checkbox/Checkbox'

type CheckboxGroupProps<T extends string | number> = Omit<ComponentPropsWithRef<'div'>, 'children'> & Sized & {
  items: readonly { value: NoInfer<T>; label: string; disabled?: boolean }[]
  name?: string
  disabled?: boolean
  value: readonly T[]
  onValueChange?: (value: T[]) => void
}

export function PCheckboxGroup<T extends string | number>({ className, items, name, disabled, size,
  value, onValueChange, ...props }: CheckboxGroupProps<T>) {
  return <div {...props} role="group" className={classes('p-checkbox-group', className)}>
    {items.map(item => <PCheckbox key={item.value} value={item.value} name={name} size={size}
      disabled={disabled || item.disabled} checked={value.includes(item.value)}
      onChange={event => onValueChange?.(event.target.checked
        ? [...value, item.value] : value.filter(v => v !== item.value))}>
      {item.label}
    </PCheckbox>)}
  </div>
}
