import { useI18n } from '../i18n'
import { useMemo, useId, useImperativeHandle, useLayoutEffect, useRef, useState } from 'react'
import { type Field, classes } from '../controlProps'
import { useFloating } from '../overlay/useFloating'

export function PAutocomplete({ options, value, onValueChange, size = 'md', disabled, className, ref,
  onChange, onClick, onBlur, onKeyDown, ...props }: Omit<Field, 'value' | 'defaultValue'> & {
  options: readonly string[]
  value: string
  onValueChange?: (value: string) => void
}) {
  const { t } = useI18n()
  const trigger = useRef<HTMLInputElement>(null)
  const panel = useRef<HTMLSpanElement>(null)
  const id = useId()
  const [active, setActive] = useState(-1)
  const [open, setOpen] = useState(false)
  const filtered = useMemo(() => {
    const text = value.toLowerCase()
    return text ? options.filter(item => item.toLowerCase().includes(text)) : options
  }, [options, value])
  const visible = open && !!filtered.length
  useImperativeHandle(ref, () => trigger.current!, [])
  useFloating(trigger, panel, visible, setOpen)
  useLayoutEffect(() => { setOpen(false) }, [disabled])
  useLayoutEffect(() => { setActive(-1) }, [options, value])
  useLayoutEffect(() => {
    panel.current?.children[active]?.scrollIntoView({ block: 'nearest' })
  }, [active])

  useLayoutEffect(() => { if (!open) setActive(-1) }, [open])

  function choose(item: string) {
    onValueChange?.(item)
    setOpen(false)
  }

  return <span className="p-autocomplete">
    <input placeholder={t('common.search')} {...props} ref={trigger} className={classes('p-select', className)} data-size={size} disabled={disabled}
      value={value} role="combobox" autoComplete="off" aria-autocomplete="list" aria-expanded={visible}
      aria-controls={visible ? id : undefined} aria-activedescendant={visible && active >= 0 ? id + '-' + active : undefined}
      onClick={event => { onClick?.(event); setOpen(true) }} onBlur={event => { onBlur?.(event); setOpen(false) }}
      onChange={event => {
        onChange?.(event)
        onValueChange?.(event.currentTarget.value)
        setOpen(true)
      }} onKeyDown={event => {
        onKeyDown?.(event)
        const count = filtered.length
        if (event.defaultPrevented || event.nativeEvent.isComposing || !count) return
        const item = filtered[active]
        if (event.key === 'Enter' && visible && item !== undefined) {
          event.preventDefault()
          choose(item)
        }
        if (event.key !== 'ArrowDown' && event.key !== 'ArrowUp') return
        event.preventDefault()
        setOpen(true)
        setActive(event.key === 'ArrowDown' ? (active + 1) % count : active <= 0 ? count - 1 : active - 1)
      }} />
    {visible && <span id={id} ref={panel} className="p-select-panel" role="listbox" popover="manual"
      onMouseDown={event => event.preventDefault()} onClick={event => event.preventDefault()}>
      {filtered.map((item, index) => <span id={id + '-' + index} key={index} role="option"
        aria-selected={item === value} data-active={index === active} onClick={() => choose(item)}>{item}</span>)}
    </span>}
  </span>
}
