import { useI18n } from '../i18n'
import { useMemo, useId, useState, type KeyboardEvent } from 'react'
import { type Value } from '../types'

export interface TreeItem<T extends Value = Value> {
  value: T
  label: string
  disabled?: boolean
  children?: readonly TreeItem<T>[]
}

interface Row<T extends Value> {
  id: string
  item: TreeItem<T>
  parent: T | undefined
  level: number
  position: number
  size: number
  open: boolean | undefined
}

export function PTree<T extends Value>({ items, label, value, onValueChange, expanded, onExpandedChange }: {
  items: readonly TreeItem<T>[]
  label?: string
  value?: T
  onValueChange?: (value: T) => void
  expanded?: readonly T[]
  onExpandedChange?: (expanded: T[]) => void
}) {
  const { t } = useI18n()
  const id = useId()
  const [focus, setFocus] = useState<T>()
  const [selection, setSelection] = useState<T>()
  const [branches, setBranches] = useState<T[]>([])
  const selected = value ?? selection
  const opened = expanded ?? branches
  const { visible, enabled, indices } = useMemo(() => {
    const expandedValues = new Set(opened)
    const visible: Row<T>[] = []
    function visit(nodes: readonly TreeItem<T>[], level: number, parent?: T) {
      nodes.forEach((item, index) => {
        const open = item.children?.length ? expandedValues.has(item.value) : undefined
        visible.push({ id: nodeId(item.value), item, parent, level, position: index + 1, size: nodes.length, open })
        if (open && item.children) visit(item.children, level + 1, item.value)
      })
    }
    visit(items, 1)
    const enabled = visible.filter(row => !row.item.disabled)
    const indices = new Map(enabled.map((row, index) => [row.item.value, index]))
    return { visible, enabled, indices }
  }, [items, opened, id])
  const index = (focus !== undefined ? indices.get(focus) : undefined)
    ?? (selected !== undefined ? indices.get(selected) : undefined) ?? 0
  const active = enabled[index]

  function nodeId(key: T) {
    return id + '-' + typeof key + '-' + encodeURIComponent(key)
  }
  function select(key: T) {
    setFocus(key)
    if (key === selected) return
    if (value === undefined) setSelection(key)
    onValueChange?.(key)
  }
  function toggle(row: Row<T>) {
    const key = row.item.value
    setFocus(key)
    const next = row.open ? opened.filter(item => item !== key) : [...opened, key]
    if (expanded === undefined) setBranches(next)
    onExpandedChange?.(next)
  }
  function navigate(event: KeyboardEvent<HTMLDivElement>) {
    if (event.altKey || event.ctrlKey || event.metaKey) return
    if (!active) return
    let next: Row<T> | undefined
    switch (event.key) {
      case 'Home': next = enabled[0]; break
      case 'End': next = enabled.at(-1); break
      case 'ArrowDown': next = enabled[index + 1]; break
      case 'ArrowUp': next = enabled[index - 1]; break
      case 'ArrowRight':
        if (active.open === false) toggle(active)
        else if (active.open) next = enabled.find(row => row.parent === active.item.value)
        break
      case 'ArrowLeft':
        if (active.open) toggle(active)
        else if (active.parent !== undefined) next = enabled[indices.get(active.parent) ?? -1]
        break
      case 'Enter':
      case ' ': select(active.item.value); break
      default: return
    }
    event.preventDefault()
    if (next) {
      setFocus(next.item.value)
      document.getElementById(next.id)?.scrollIntoView?.({ block: 'nearest' })
    }
  }

  return (
    <div className="p-tree" role="tree" tabIndex={0} aria-label={label ?? t('tree.label')}
      aria-activedescendant={active?.id} onKeyDown={navigate}>
      {visible.map(row => (
        <div key={row.id} id={row.id} role="treeitem" data-size="md"
          data-active={row === active} aria-level={row.level} aria-posinset={row.position} aria-setsize={row.size}
          aria-disabled={row.item.disabled} aria-expanded={row.open} aria-selected={selected === row.item.value}
          style={{ paddingInlineStart: row.level === 1 ? 0 : `calc(${row.level - 1} * var(--p-spacing-lg))` }} onClick={() => !row.item.disabled && select(row.item.value)}>
          {row.open === undefined ? <span aria-hidden="true" /> : (
            <span aria-hidden="true" onClick={event => {
              event.stopPropagation()
              if (!row.item.disabled) toggle(row)
            }}><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden="true"><path d="M9 6l6 6-6 6" /></svg></span>
          )}
          {row.item.label}
        </div>
      ))}
    </div>
  )
}
