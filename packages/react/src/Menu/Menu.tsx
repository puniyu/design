import { useI18n } from '../i18n'
import { useEffect, useState, type KeyboardEvent } from 'react'
import { type Value } from '../types'

export interface MenuItem<T extends Value = Value> {
  label: string
  value: T
  href?: string
  disabled?: boolean
  children?: readonly MenuItem<T>[]
}

interface MenuProps<T extends Value> {
  items: readonly MenuItem<T>[]
  value: T
  onValueChange: (value: T) => void
  label?: string
}

function selectedBranches<T extends Value>(items: readonly MenuItem<T>[], value: T) {
  function contains(item: MenuItem<T>): boolean {
    return item.children?.length ? item.children.some(contains) : item.value === value
  }
  return items.filter(item => item.children?.some(contains)).map(item => item.value)
}

function MenuList<T extends Value>({ items, value, onValueChange }: MenuProps<T>) {
  const [expanded, setExpanded] = useState(() => new Set(selectedBranches(items, value)))
  useEffect(() => {
    const selected = selectedBranches(items, value)
    setExpanded(previous => selected.every(key => previous.has(key)) ? previous : new Set([...previous, ...selected]))
  }, [items, value])

  function toggle(key: T) {
    setExpanded(previous => {
      const next = new Set(previous)
      if (!next.delete(key)) next.add(key)
      return next
    })
  }
  return (
    <ul>
      {items.map(item => {
        const branch = !!item.children?.length
        const open = branch && !item.disabled && expanded.has(item.value)
        function activate() {
          if (branch) toggle(item.value)
          else if (item.value !== value) onValueChange(item.value)
        }
        const current = !branch && value === item.value ? 'page' : undefined
        return (
          <li key={typeof item.value + '-' + item.value}>
            {item.href && !item.disabled && !branch ? (
              <a href={item.href} aria-current={current} onClick={activate}>{item.label}</a>
            ) : (
              <button type="button" disabled={item.disabled} aria-current={current} aria-expanded={branch ? open : undefined}
                onClick={activate}>{item.label}</button>
            )}
            {open && item.children && <MenuList items={item.children} value={value} onValueChange={onValueChange} />}
          </li>
        )
      })}
    </ul>
  )
}

export function PMenu<T extends Value>({ label, ...props }: MenuProps<T>) {
  const { t } = useI18n()
  function navigate(event: KeyboardEvent<HTMLElement>) {
    const current = event.target
    if (event.altKey || event.ctrlKey || event.metaKey || !(current instanceof HTMLElement)) return
    const selector = 'button:enabled, a[href]'
    const entries = Array.from(event.currentTarget.querySelectorAll<HTMLElement>(selector))
    const index = entries.indexOf(current)
    if (index < 0) return
    let target: HTMLElement | undefined | null
    switch (event.key) {
      case 'Home': target = entries[0]; break
      case 'End': target = entries.at(-1); break
      case 'ArrowDown': target = entries[index + 1] ?? entries[0]; break
      case 'ArrowUp': target = entries.at(index - 1); break
      case 'ArrowRight':
        if (current.ariaExpanded === 'false') current.click()
        else if (current.ariaExpanded === 'true') target = current.nextElementSibling?.querySelector<HTMLElement>(selector)
        break
      case 'ArrowLeft':
        if (current.ariaExpanded === 'true') current.click()
        else target = current.closest('ul')?.parentElement?.querySelector<HTMLButtonElement>(':scope > button')
        break
      default: return
    }
    event.preventDefault()
    target?.focus()
  }
  return (
    <nav className="p-menu" aria-label={label ?? t('navigation.menu')} onKeyDown={navigate}>
      <MenuList {...props} />
    </nav>
  )
}
