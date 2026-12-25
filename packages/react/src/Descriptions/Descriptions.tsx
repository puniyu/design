import { type ReactNode } from 'react'

export interface DescriptionItem {
  label: string
  value: string | number
}

export function PDescriptions<T extends DescriptionItem>({ items, renderItem }: {
  items: readonly T[]
  renderItem?: (item: T, index: number) => ReactNode
}) {
  return (
    <dl className="p-descriptions">
      {items.map((item, index) => (
        <div key={index}>
          <dt>{item.label}</dt>
          <dd>{renderItem ? renderItem(item, index) : item.value}</dd>
        </div>
      ))}
    </dl>
  )
}
