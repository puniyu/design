import { type ReactNode } from 'react'

export function PStatistic({ label, value, locale, precision, renderValue }: {
  label: string
  value: number
  locale?: string
  precision?: number
  renderValue?: (formatted: string, value: number) => ReactNode
}) {
  const digits = precision === undefined ? undefined : Math.min(100, Math.max(0, precision || 0))
  const formatted = new Intl.NumberFormat(locale?.replaceAll('_', '-') || undefined, {
    minimumFractionDigits: digits,
    maximumFractionDigits: digits,
  }).format(value)
  return (
    <dl className="p-statistic">
      <dt>{label}</dt>
      <dd>{renderValue ? renderValue(formatted, value) : formatted}</dd>
    </dl>
  )
}
