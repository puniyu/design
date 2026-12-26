import { useI18n } from '../i18n'
import { useMemo, useId, useImperativeHandle, useLayoutEffect, useRef, useState } from 'react'
import { PTree, type TreeItem } from '../Tree/Tree'
import { useFloating } from '../overlay/useFloating'
import { type Value } from '../types'
import { type Field, classes } from '../controlProps'

export function PTreeSelect<T extends Value>({ items, value, onValueChange, disabled, required, label: customLabel,
  size = 'md', name, form, className, ref, onClick, onKeyDown, ...props }: Omit<Field, 'value' | 'defaultValue'> & {
  items: readonly TreeItem<T>[]
  value?: T
  onValueChange?: (value: T) => void
  label?: string
}) {
  const { t } = useI18n()
  const label = customLabel ?? t('select.tree')
  const id = useId()
  const trigger = useRef<HTMLInputElement>(null)
  const panel = useRef<HTMLDivElement>(null)
  const [open, setOpen] = useState(false)
  const [expanded, setExpanded] = useState<T[]>([])
  useImperativeHandle(ref, () => trigger.current!, [])
  useFloating(trigger, panel, open, setOpen)

  const selected = useMemo(() => {
    function find(nodes: readonly TreeItem<T>[]): TreeItem<T> | undefined {
      for (const item of nodes) {
        if (item.value === value) return item
        const child = item.children && find(item.children)
        if (child) return child
      }
    }
    return value === undefined ? undefined : find(items)
  }, [items, value])
  useLayoutEffect(() => { setOpen(false) }, [disabled])
  useLayoutEffect(() => {
    trigger.current?.setCustomValidity(required && !selected ? t('select.required') : '')
  }, [required, selected, t])
  useLayoutEffect(() => {
    const tree = panel.current?.querySelector<HTMLElement>('[role=tree]')
    if (tree) {
      tree.id = id
      tree.focus()
    }
  }, [open, id])

  return <div className="p-select-wrap" data-size={size}>
    <input aria-label={label} placeholder={t('common.select')} {...props} ref={trigger} className={classes('p-select p-tree-select', className)} data-size={size}
      disabled={disabled} form={form} aria-required={required} value={selected?.label ?? ''} inputMode="none"
      autoComplete="off" role="combobox" aria-haspopup="tree" aria-expanded={open} aria-controls={open ? id : undefined}
      onMouseDown={event => {
        props.onMouseDown?.(event)
        if (open) event.preventDefault()
      }} onChange={() => {}} onBeforeInput={event => event.preventDefault()} onClick={event => {
        onClick?.(event)
        if (!event.defaultPrevented) setOpen(!open)
      }} onKeyDown={event => {
        onKeyDown?.(event)
        if (event.defaultPrevented || event.nativeEvent.isComposing || !['ArrowDown', 'Enter', ' '].includes(event.key)) return
        event.preventDefault()
        setOpen(true)
      }} />
    <span aria-hidden="true">▾</span>
    {name && selected && <input type="hidden" name={name} form={form} disabled={disabled || selected.disabled} value={selected.value} />}
    {open && <div ref={panel} className="p-select-panel" popover="manual"
      onMouseDown={event => event.preventDefault()} onBlur={() => setOpen(false)}>
      <PTree items={items} label={label} value={value} expanded={expanded} onExpandedChange={setExpanded}
        onValueChange={next => {
          onValueChange?.(next)
          setOpen(false)
          trigger.current?.focus()
        }} />
    </div>}
  </div>
}
