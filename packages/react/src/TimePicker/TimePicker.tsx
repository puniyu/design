import { type Field, classes } from '../controlProps'

export function PTimePicker({ size = 'md', className, ...props }: Field) {
  return <input {...props} type="time" className={classes('p-time-picker', className)} data-size={size} />
}
