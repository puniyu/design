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
  clearLabel?: string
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
  startLabel = '开始日期', endLabel = '结束日期', clearLabel = '清空' }: DateRangePickerProps) {
  const id = useId()
  const error = min > max || !valid(start, min, max) || !valid(end, min, max)
    ? `请选择 ${min} 至 ${max} 之间的日期` : end && start > end ? '结束日期不能早于开始日期' : ''
  const blocked = disabled || readOnly || !onValueChange
  return <div className={classes('p-date-range-picker', className)} role="group" aria-label={startLabel + ' – ' + endLabel}>
    {[startLabel, endLabel].map((label, i) => <label key={i}>
      {label}
      <PDatePicker value={i ? end : start} size={size} min={min} max={max} disabled={disabled}
        readOnly={readOnly || !onValueChange} aria-invalid={!!error} aria-describedby={error ? id : undefined}
        onChange={event => {
          const next = event.currentTarget.value
          if (!blocked) onValueChange(i ? [start, next] : [next, end])
        }} />
    </label>)}
    <PButton variant="secondary" size={size} disabled={blocked || (!start && !end)}
      onClick={() => onValueChange?.(['', ''])}>{clearLabel}</PButton>
    <span id={id} role="status">{error}</span>
  </div>
}
