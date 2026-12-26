import { useI18n } from '../i18n'
import { type NumericProps, classes } from '../controlProps'

export function PColorPicker({ size = 'md', className, onChange, onValueChange, ...props }: NumericProps<string>) {
  const { locale } = useI18n()
  return <label className="p-color-picker-wrap" data-size={size}>
    <input lang={locale} {...props} type="color" className={classes('p-color-picker', className)} data-size={size}
      onChange={event => {
        onChange?.(event)
        onValueChange?.(event.currentTarget.value)
      }} />
    <span aria-hidden="true"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><path d="m6 9 6 6 6-6" /></svg></span>
  </label>
}
