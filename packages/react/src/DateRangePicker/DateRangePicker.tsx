import { useI18n } from '../i18n'
import { useId } from 'react'
import { PButton } from '../Button/Button'
import { PDatePicker } from '../DatePicker/DatePicker'
import { type Sized, classes } from '../controlProps'

type DateRangePickerProps = Sized & {
  value?: [string, string]
  onValueChange?: (value: [string, string]) => void
  min?: string
  max?: string
  disabled?: boolean
  readOnly?: boolean
  startLabel?: string
  endLabel?: string
  className?: string
}

function valid(value: string, min: string, max: string) {
  if (!value) return true
  const date = new Date(value)
  return /^\d{4}-\d{2}-\d{2}$/.test(value) && value >= min && value <= max &&
    Number.isFinite(date.getTime()) && date.toISOString().startsWith(value)
}

export function PDateRangePicker({ value: [start, end] = ['', ''], onValueChange, size = 'md',
  min = '0001-01-01', max = '9999-12-31', disabled, readOnly, className,
  startLabel: startText, endLabel: endText }: DateRangePickerProps) {
  const id = useId()
  const { t, locale } = useI18n()
  function display(value: string) {
    const date = new Date(value)
    return valid(value, '0001-01-01', '9999-12-31') && value
      ? new Intl.DateTimeFormat(locale, { timeZone: 'UTC' }).format(date) : value
  }
  const startLabel = startText ?? t('date.start')
  const endLabel = endText ?? t('date.end')
  const error = min > max || !valid(start, min, max) || !valid(end, min, max)
    ? t('date.range', { min: display(min), max: display(max) }) : end && start > end ? t('date.order') : ''
  const blocked = disabled || readOnly || !onValueChange
  return <div className={classes('p-date-range-picker', className)} role="group" aria-label={startLabel + ' – ' + endLabel}>
    {[startLabel, endLabel].map((label, i) => <label key={i}>
      {label}
      <PDatePicker aria-label={label} value={i ? end : start} size={size} min={min} max={max} disabled={disabled}
        readOnly={readOnly || !onValueChange} aria-invalid={!!error} aria-describedby={error ? id : undefined}
        onChange={event => {
          const next = event.currentTarget.value
          if (!blocked) onValueChange(i ? [start, next] : [next, end])
        }} />
    </label>)}
    <PButton variant="secondary" size={size} disabled={blocked || (!start && !end)}
      onClick={() => onValueChange?.(['', ''])}>{t('common.clear')}</PButton>
    <span id={id} role="status">{error}</span>
  </div>
}
