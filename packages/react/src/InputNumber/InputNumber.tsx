import { classes, type NumericProps } from '../controlProps'

export function PInputNumber({ size = 'md', className, value, defaultValue, onChange, onValueChange,
  onBlur, onKeyDown, ...props }: NumericProps<number | null>) {
  function commit(field: HTMLInputElement) {
    if (field.readOnly || field.matches(':disabled')) return
    if (field.validity.rangeUnderflow) field.value = field.min
    else if (field.validity.rangeOverflow) field.value = field.max
    else return
    const next = field.valueAsNumber
    if (value !== undefined) field.value = String(value ?? '')
    onValueChange?.(next)
  }
  return <input {...props} type="number" className={classes('p-input-number', className)} data-size={size}
    value={value === null ? '' : value} defaultValue={defaultValue ?? undefined}
    onChange={event => {
      const next = event.currentTarget.valueAsNumber
      onChange?.(event)
      onValueChange?.(Number.isNaN(next) ? null : next)
    }}
    onBlur={event => {
      commit(event.currentTarget)
      onBlur?.(event)
    }}
    onKeyDown={event => {
      onKeyDown?.(event)
      if (event.key === 'Enter' && !event.nativeEvent.isComposing && !event.defaultPrevented) commit(event.currentTarget)
    }} />
}
