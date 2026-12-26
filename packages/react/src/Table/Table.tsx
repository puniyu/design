import { useI18n } from '../i18n'
import { useMemo, useState, type ReactNode } from 'react'
import { type Value } from '../types'

export interface TableColumn<T> {
  key: keyof T & string
  label: string
  sortable?: boolean
  numeric?: boolean
}

export function PTable<K extends string, T extends Record<K, Value>>({
  rows, columns, rowKey, label, renderCell, empty,
}: {
  rows: readonly T[]
  columns: readonly TableColumn<T>[]
  rowKey: K
  label?: string
  renderCell?: (row: T, column: TableColumn<T>, value: T[keyof T & string]) => ReactNode
  empty?: ReactNode
}) {
  const { t, locale } = useI18n()
  const [sort, setSort] = useState<{ key: keyof T & string; direction: 'ascending' | 'descending' }>()
  const sorted = useMemo(() => {
    if (!sort || !columns.some(column => column.sortable && column.key === sort.key)) return rows
    const sign = sort.direction === 'ascending' ? 1 : -1
    const { compare } = new Intl.Collator(locale)
    return [...rows].sort((a, b) => {
      const x = a[sort.key]
      const y = b[sort.key]
      return sign * (typeof x === 'number' && typeof y === 'number' ? x - y : compare(String(x), String(y)))
    })
  }, [rows, columns, sort, locale])

  return (
    <div className="p-table" tabIndex={0} role="region" aria-label={label ?? t('table.label')}>
      <table aria-label={label ?? t('table.label')}>
        <thead>
          <tr>{columns.map(column => {
            const direction = column.sortable && sort?.key === column.key ? sort.direction : undefined
            return (
              <th key={column.key} scope="col" className={column.numeric ? 'numeric' : undefined} aria-sort={direction}>
                {column.sortable ? (
                  <button type="button" data-size="md" onClick={() => setSort({
                    key: column.key, direction: direction === 'ascending' ? 'descending' : 'ascending',
                  })}>
                    {column.label}{' '}<span aria-hidden="true">{!direction ? '↕' : direction === 'ascending' ? '↑' : '↓'}</span>
                  </button>
                ) : column.label}
              </th>
            )
          })}</tr>
        </thead>
        <tbody>
          {sorted.map(row => (
            <tr key={row[rowKey]}>{columns.map(column => (
              <td key={column.key} className={column.numeric ? 'numeric' : undefined}>
                {renderCell ? renderCell(row, column, row[column.key]) : String(row[column.key] ?? '')}
              </td>
            ))}</tr>
          ))}
          {!rows.length && <tr><td colSpan={columns.length}>{empty === undefined ? t('table.empty') : empty}</td></tr>}
        </tbody>
      </table>
    </div>
  )
}
