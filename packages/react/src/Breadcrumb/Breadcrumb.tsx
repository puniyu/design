import { type ReactNode } from 'react'

export interface BreadcrumbItem {
  label: string
  href?: string
}

export function PBreadcrumb<T extends BreadcrumbItem>({ items, separator = '/', label = '面包屑', renderItem }: {
  items: readonly T[]
  separator?: ReactNode
  label?: string
  renderItem?: (item: T, index: number) => ReactNode
}) {
  return (
    <nav className="p-breadcrumb" aria-label={label}>
      <ol>
        {items.map((item, index) => (
          <li key={index}>
            {index > 0 && <span aria-hidden="true">{separator}</span>}
            {index === items.length - 1 ? <span aria-current="page">{item.label}</span>
              : renderItem ? renderItem(item, index)
              : item.href ? <a href={item.href}>{item.label}</a> : <span>{item.label}</span>}
          </li>
        ))}
      </ol>
    </nav>
  )
}
