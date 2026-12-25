import { classes, type NumericProps } from '../controlProps'

export function PSlider({ size = 'md', className, onChange, onValueChange, ...props }: NumericProps<number>) {
  return <input {...props} type="range" className={classes('p-slider', className)} data-size={size}
    onChange={event => {
      const value = event.currentTarget.valueAsNumber
      onChange?.(event)
      onValueChange?.(value)
    }} />
}
