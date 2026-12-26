import { PickerIndicator } from '../Input/PickerIndicator'
import { type Field, classes } from '../controlProps'

export function PDatePicker({ size = 'md', className, ...props }: Field) {
  return <span className="p-picker-wrap" data-size={size}>
    <input {...props} type="date" className={classes('p-date-picker', className)} data-size={size} />
    <PickerIndicator type="date" />
  </span>
}
