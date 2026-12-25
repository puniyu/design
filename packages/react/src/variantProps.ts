import { type ComponentPropsWithRef } from 'react'

export type VariantProps = ComponentPropsWithRef<'span'> & {
  variant?: 'neutral' | 'accent' | 'info' | 'success' | 'warning' | 'danger'
}
