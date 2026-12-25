import { type Field, classes } from '../controlProps'

export function PDatePicker({ size = 'md', className, ...props }: Field) {
  return <input {...props} type="date" className={classes('p-date-picker', className)} data-size={size} />
}
