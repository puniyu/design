import { type ReactNode } from 'react'

export interface TimelineItem {
  label: string
  time?: string
}

export function PTimeline<T extends TimelineItem>({ items, renderItem }: {
  items: readonly T[]
  renderItem?: (item: T, index: number) => ReactNode
}) {
  return (
    <ol className="p-timeline">
      {items.map((item, index) => (
        <li key={index}>
          {renderItem ? renderItem(item, index) : <>
            {item.time && <span>{item.time}</span>}
            {item.label}
          </>}
        </li>
      ))}
    </ol>
  )
}
