import { type NumericProps, classes } from '../controlProps'

export function PColorPicker({ size = 'md', className, onChange, onValueChange, ...props }: NumericProps<string>) {
  return <input {...props} type="color" className={classes('p-color-picker', className)} data-size={size}
    onChange={event => {
      onChange?.(event)
      onValueChange?.(event.currentTarget.value)
    }} />
}
