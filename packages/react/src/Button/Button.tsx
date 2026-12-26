import { Children, type ComponentPropsWithRef } from 'react'
import { type Sized, classes } from '../controlProps'

type ButtonProps = ComponentPropsWithRef<'button'> & Sized & {
  variant?: 'primary' | 'secondary' | 'ghost' | 'danger'
  loading?: boolean
}

export function PButton({ variant = 'primary', size = 'md', type = 'button', loading, disabled,
  className, onClick, ...props }: ButtonProps) {
  const busy = (loading && !disabled) || undefined
  return <button {...props} className={classes('p-button', className)} data-variant={variant}
    data-mixed={Children.toArray(props.children).length > 1 || undefined}
    data-size={size} type={type} disabled={disabled} aria-busy={busy ?? props['aria-busy']}
    aria-disabled={busy ?? props['aria-disabled']} onClick={event => {
      if (disabled || loading) {
        event.preventDefault()
        event.stopPropagation()
        event.nativeEvent.stopImmediatePropagation()
        return
      }
      onClick?.(event)
    }} />
}
