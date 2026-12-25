import { type ReactNode } from 'react'

export interface ListItem {
  label: string
}

export function PList<T extends ListItem>({ items, renderItem, empty = '暂无数据' }: {
  items: readonly T[]
  renderItem?: (item: T, index: number) => ReactNode
  empty?: ReactNode
}) {
  if (!items.length) return <p className="p-list p-list--empty">{empty}</p>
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
