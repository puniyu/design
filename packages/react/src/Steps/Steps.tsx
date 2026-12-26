import { useI18n } from '../i18n'
import { type KeyboardEvent, type ReactNode } from 'react'
import { type Value } from '../types'

export interface StepItem {
  label: string
  value: Value
  disabled?: boolean
}

export function PSteps<T extends StepItem>({ items, label, value, onValueChange, renderItem }: {
  items: readonly T[]
  label?: string
  value: T['value']
  onValueChange: (value: T['value']) => void
  renderItem?: (item: T, index: number) => ReactNode
}) {
  const { t } = useI18n()
  const current = items.findIndex(item => item.value === value)

  function navigate(event: KeyboardEvent<HTMLOListElement>) {
    if (event.altKey || event.ctrlKey || event.metaKey) return
    const buttons = Array.from(event.currentTarget.querySelectorAll<HTMLButtonElement>(':scope > li > button:enabled'))
    const index = buttons.indexOf(event.target as HTMLButtonElement)
    if (index < 0) return
    const last = buttons.length - 1
    let next: number
    switch (event.key) {
      case 'ArrowLeft':
      case 'ArrowUp': next = index === 0 ? last : index - 1; break
      case 'ArrowRight':
      case 'ArrowDown': next = index === last ? 0 : index + 1; break
      case 'Home': next = 0; break
      case 'End': next = last; break
      default: return
    }
    event.preventDefault()
    buttons[next]?.focus()
    buttons[next]?.click()
  }

  return (
    <ol className="p-steps" aria-label={label ?? t('navigation.steps')} onKeyDown={navigate}>
      {items.map((item, index) => (
        <li key={typeof item.value + '-' + item.value}>
          <button
            type="button"
            disabled={item.disabled}
            aria-current={index === current ? 'step' : undefined}
            data-finished={index < current || undefined}
            onClick={() => { if (item.value !== value) onValueChange(item.value) }}
          >
            <span>{index < current ? '✓' : index + 1}</span>
            {renderItem ? renderItem(item, index) : item.label}
          </button>
        </li>
      ))}
    </ol>
  )
}
