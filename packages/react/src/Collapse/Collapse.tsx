import { useId, useState, type ReactNode } from 'react'
import { type Value } from '../types'

export interface CollapseItem {
  value: Value
  label: string
  disabled?: boolean
  content?: ReactNode
}

export function PCollapse<T extends CollapseItem>({ items, multiple, value, onValueChange, renderContent }: {
  items: readonly T[]
  multiple?: boolean
  value?: readonly T['value'][]
  onValueChange?: (keys: T['value'][]) => void
  renderContent?: (item: T) => ReactNode
}) {
  const id = useId()
  const [expanded, setExpanded] = useState<T['value'][]>([])
  const keys = value ?? expanded
  const opened = multiple ? new Set(keys) : undefined
  return (
    <div className="p-collapse">
      {items.map(item => {
        const key = item.value
        const header = id + '-' + typeof key + '-' + encodeURIComponent(key)
        const open = opened ? opened.has(key) : keys[0] === key
        function toggle() {
          const next = multiple ? open ? keys.filter(entry => entry !== key) : [...keys, key] : open ? [] : [key]
          if (value === undefined) setExpanded(next)
          onValueChange?.(next)
        }
        return (
          <div key={header}>
            <h3>
              <button id={header} type="button" data-size="md" aria-expanded={open} aria-controls={'panel-' + header}
                disabled={item.disabled} onClick={toggle}>
                {item.label}<span aria-hidden="true">{open ? '−' : '+'}</span>
              </button>
            </h3>
            <div id={'panel-' + header} role="region" aria-labelledby={header} hidden={!open}>
              {renderContent ? renderContent(item) : item.content}
            </div>
          </div>
        )
      })}
    </div>
  )
}
