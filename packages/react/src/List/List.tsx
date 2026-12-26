import { type ReactNode } from 'react'
import { useI18n } from '../i18n'

export interface ListItem {
  label: string
}

export function PList<T extends ListItem>({ items, renderItem, empty }: {
  items: readonly T[]
  renderItem?: (item: T, index: number) => ReactNode
  empty?: ReactNode
}) {
  const { t } = useI18n()
  if (!items.length) return <p className="p-list p-list--empty">{empty === undefined ? t('common.empty') : empty}</p>
  return (
    <ul className="p-list">
      {items.map((item, index) => (
        <li key={index}>
          {renderItem ? renderItem(item, index) : item.label}
        </li>
      ))}
    </ul>
  )
}
