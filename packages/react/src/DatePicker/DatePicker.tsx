import { useI18n } from '../i18n'
import { PickerIndicator } from '../Input/PickerIndicator'
import { type Field, classes } from '../controlProps'

export function PDatePicker({ size = 'md', className, ...props }: Field) {
  const { locale } = useI18n()
  return <span className="p-picker-wrap" data-size={size}>
    <input lang={locale} {...props} type="date" className={classes('p-date-picker', className)} data-size={size} />
    <PickerIndicator type="date" />
  </span>
}
