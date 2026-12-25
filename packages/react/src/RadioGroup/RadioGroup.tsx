import { type ComponentPropsWithRef, useId } from 'react'
import { type Sized, classes } from '../controlProps'
import { PRadio } from '../Radio/Radio'

type RadioGroupProps<T extends string | number> = Omit<ComponentPropsWithRef<'div'>, 'children'> & Sized & {
  items: readonly { value: NoInfer<T>; label: string; disabled?: boolean }[]
  name?: string
  disabled?: boolean
  value: T
  onValueChange?: (value: T) => void
}

export function PRadioGroup<T extends string | number>({ className, items, name, disabled, size,
  value, onValueChange, ...props }: RadioGroupProps<T>) {
  const id = useId()
  return <div {...props} role="radiogroup" className={classes('p-radio-group', className)}>
    {items.map(item => <PRadio key={item.value} value={item.value} name={name ?? id} size={size}
      disabled={disabled || item.disabled} checked={value === item.value}
      onChange={() => onValueChange?.(item.value)}>
      {item.label}
    </PRadio>)}
  </div>
}
