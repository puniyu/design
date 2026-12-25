import type { ComponentPropsWithRef, ReactNode } from 'react'

export type Sized = { size?: 'sm' | 'md' | 'lg' }
export type Field = Omit<ComponentPropsWithRef<'input'>, 'size' | 'type' | 'children'> & Sized

export function classes(base: string, extra?: string) {
  return extra ? `${base} ${extra}` : base
}

export type ChoiceProps = Field & { children?: ReactNode }

export type NumericProps<T> = Omit<Field, 'value' | 'defaultValue'> & {
  value?: T
  defaultValue?: T
  onValueChange?: (value: T) => void
}
