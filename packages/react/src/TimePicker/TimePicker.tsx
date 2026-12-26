import { PickerIndicator } from '../Input/PickerIndicator'
import { type Field, classes } from '../controlProps'

export function PTimePicker({ size = 'md', className, ...props }: Field) {
  return <span className="p-picker-wrap" data-size={size}>
    <input {...props} type="time" className={classes('p-time-picker', className)} data-size={size} />
    <PickerIndicator type="time" />
  </span>
}
