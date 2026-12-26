import { useI18n } from '../i18n'
import { useEffect, useRef } from 'react'

export function PPagination({ total, pageSize = 10, disabled, label, value, onValueChange }: {
  total: number
  pageSize?: number
  disabled?: boolean
  label?: string
  value: number
  onValueChange: (page: number) => void
}) {
  const { t } = useI18n()
  const size = Number.isFinite(pageSize) ? Math.max(1, Math.floor(pageSize)) : 1
  const count = Number.isFinite(total) ? Math.max(1, Math.ceil(total / size)) : 1
  const page = Math.min(count, Math.max(1, Math.floor(value) || 1))
  const start = Math.max(1, Math.min(page - 2, count - 4))
  const pages = Array.from({ length: Math.min(5, count) }, (_, index) => start + index)
  const normalized = useRef<{ value: number; page: number } | null>(null)
  useEffect(() => {
    if (page === value) normalized.current = null
    else if (!Object.is(normalized.current?.value, value) || normalized.current?.page !== page) {
      normalized.current = { value, page }
      onValueChange(page)
    }
  }, [page, value, onValueChange])

  return (
    <nav className="p-pagination" aria-label={label ?? t('pagination.label')}>
      <button type="button" data-size="md" aria-label={t('common.previous')} disabled={disabled || page === 1} onClick={() => onValueChange(page - 1)}><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden="true"><path d="M15 6l-6 6 6 6" /></svg></button>
      {pages.map(number => (
        <button key={number} type="button" data-size="md" aria-label={t('pagination.page', { page: number, total: count })}
          aria-current={number === page ? 'page' : undefined} disabled={disabled} onClick={() => { if (number !== value) onValueChange(number) }}>
          {number}
        </button>
      ))}
      <button type="button" data-size="md" aria-label={t('common.next')} disabled={disabled || page === count} onClick={() => onValueChange(page + 1)}><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden="true"><path d="M9 6l6 6-6 6" /></svg></button>
    </nav>
  )
}
