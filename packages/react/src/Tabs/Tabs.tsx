import { useI18n } from '../i18n'
import { useId, type KeyboardEvent, type ReactNode } from 'react'
import { type Value } from '../types'

export interface TabItem<T extends Value = Value> {
  label: string
  value: T
  disabled?: boolean
  content?: ReactNode
}

export function PTabs<T extends TabItem>({ items, label, value, onValueChange, renderPanel }: {
  items: readonly T[]
  label?: string
  value: T['value']
  onValueChange: (value: T['value']) => void
  renderPanel?: (item: T) => ReactNode
}) {
  const { t } = useI18n()
  const id = useId()
  const enabled = items.filter(item => !item.disabled)
  const active = enabled.find(item => item.value === value) ?? enabled[0]
  function tabId(key: Value) {
    return id + '-' + typeof key + '-' + encodeURIComponent(key)
  }
  function navigate(event: KeyboardEvent<HTMLDivElement>) {
    if (event.altKey || event.ctrlKey || event.metaKey) return
    const target = event.target
    if (!(target instanceof HTMLButtonElement)) return
    const index = enabled.findIndex(item => tabId(item.value) === target.id)
    if (index < 0) return
    const last = enabled.length - 1
    let next: number
    switch (event.key) {
      case 'ArrowLeft': next = index === 0 ? last : index - 1; break
      case 'ArrowRight': next = index === last ? 0 : index + 1; break
      case 'Home': next = 0; break
      case 'End': next = last; break
      default: return
    }
    event.preventDefault()
    const item = enabled[next]
    if (!item) return
    if (value !== item.value) onValueChange(item.value)
    document.getElementById(tabId(item.value))?.focus()
  }
  return (
    <div className="p-tabs">
      <div role="tablist" aria-label={label ?? t('navigation.tabs')} onKeyDown={navigate}>
        {items.map(item => (
          <button key={tabId(item.value)} id={tabId(item.value)} type="button" role="tab" data-size="md"
            disabled={item.disabled} aria-selected={item === active} aria-controls={'panel-' + tabId(item.value)}
            tabIndex={item === active ? 0 : -1} onClick={() => { if (item.value !== value) onValueChange(item.value) }}>
            {item.label}
          </button>
        ))}
      </div>
      {items.map(item => (
        <div key={tabId(item.value)} id={'panel-' + tabId(item.value)} role="tabpanel"
          aria-labelledby={tabId(item.value)} hidden={item !== active} tabIndex={0}>
          {item === active && (renderPanel ? renderPanel(item) : item.content)}
        </div>
      ))}
    </div>
  )
}
