import { useI18n } from '../i18n'
import { useMemo, useId, useImperativeHandle, useLayoutEffect, useRef, useState, type ComponentPropsWithRef, type KeyboardEvent } from 'react'
import { useFloating } from '../overlay/useFloating'
import { type Value } from '../types'

type Option<T> = { label: string, value: T, disabled?: boolean }
type Sized = { size?: 'sm' | 'md' | 'lg', placeholder?: string }
type NativeProps = Omit<ComponentPropsWithRef<'select'>, 'size'> & Sized & {
  options?: undefined
} & (
  | { multiple?: false, onValueChange?: (value: string) => void }
  | { multiple: true, onValueChange?: (value: string[]) => void }
)
type OptionsProps<T extends Value> = Omit<ComponentPropsWithRef<'input'>, 'size' | 'type' | 'children' | 'value' | 'defaultValue'> & Sized & {
  options: readonly Option<T>[]
  searchable?: boolean
} & (
  | { multiple?: false, value: T, onValueChange?: (value: T) => void }
  | { multiple: true, value: T[], onValueChange?: (value: T[]) => void }
)

export function PSelect<T extends Value>(props: NativeProps | OptionsProps<T>) {
  if (props.options) return <OptionsSelect {...props} />
  const { size = 'md', className = '', onChange, onValueChange, multiple, options, ...rest } = props
  return <select {...rest} multiple={multiple} className={('p-select ' + className).trim()} data-size={size} onChange={event => {
    onChange?.(event)
    const select = event.currentTarget
    if (multiple) onValueChange?.(Array.from(select.selectedOptions, option => option.value))
    else onValueChange?.(select.value)
  }} />
}

function OptionsSelect<T extends Value>({ options, value, onValueChange, searchable, multiple,
  size = 'md', ref, disabled, required, name, form, placeholder, className = '', onChange, onClick,
  onBlur, onFocus, onKeyDown, onBeforeInput, ...props }: OptionsProps<T>) {
  const { t } = useI18n()
  const id = useId()
  const trigger = useRef<HTMLInputElement>(null)
  const panel = useRef<HTMLSpanElement>(null)
  const [open, setOpen] = useState(false)
  const [query, setQuery] = useState('')
  const [active, setActive] = useState(-1)
  useImperativeHandle(ref, () => trigger.current!, [])
  useFloating(trigger, panel, open, setOpen)

  const values = useMemo(() => new Set<T>(multiple ? value : [value]), [multiple, value])
  const selected = useMemo(() => options.filter(option => values.has(option.value)), [options, values])
  const display = useMemo(() => selected.map(option => option.label).join(t('select.separator')), [selected, t])
  const text = query.trim().toLowerCase()
  const filtered = useMemo(() => text ? options.filter(option => option.label.toLowerCase().includes(text)) : options, [options, text])
  const first = useMemo(() => {
    const current = filtered.findIndex(option => !option.disabled && values.has(option.value))
    return current >= 0 ? current : filtered.findIndex(option => !option.disabled)
  }, [filtered, values])

  function selectText() {
    if (searchable && trigger.current?.matches(':focus')) trigger.current.select()
  }
  useLayoutEffect(() => { setOpen(false) }, [disabled, searchable, multiple])
  useLayoutEffect(() => {
    trigger.current?.setCustomValidity(required && !selected.length ? t('select.required') : '')
  }, [required, selected.length, t])
  useLayoutEffect(() => {
    if (!open) {
      setQuery('')
      setActive(-1)
      selectText()
    }
  }, [open])
  useLayoutEffect(() => {
    if (open) setActive(first)
  }, [options, query])
  useLayoutEffect(() => {
    panel.current?.children[active]?.scrollIntoView({ block: 'nearest' })
  }, [active, options, query])

  function show() {
    if (!open) setActive(first)
    setOpen(true)
  }
  function choose(option: Option<T>) {
    if (disabled || option.disabled) return
    if (multiple) {
      const next = new Set(values)
      if (!next.delete(option.value)) next.add(option.value)
      onValueChange?.([...next])
      setQuery('')
    } else {
      onValueChange?.(option.value)
      setOpen(false)
    }
  }
  function keydown(event: KeyboardEvent<HTMLInputElement>) {
    onKeyDown?.(event)
    if (event.defaultPrevented || event.nativeEvent.isComposing || disabled) return
    const { key } = event
    if (key === 'Tab') setOpen(false)
    if (key === 'Enter' || (!searchable && key === ' ')) {
      event.preventDefault()
      if (!open) show()
      else if (filtered[active]) choose(filtered[active])
    }
    if (key !== 'ArrowDown' && key !== 'ArrowUp') return
    event.preventDefault()
    const direction = key === 'ArrowDown' ? 1 : -1
    if (!open) {
      show()
      if (direction === 1 || selected.length) return
    }
    const count = filtered.length
    for (let step = 1; step <= count; step++) {
      const index = ((open ? active : 0) + direction * step + count) % count
      if (!filtered[index]?.disabled) {
        setActive(index)
        return
      }
    }
    setActive(-1)
  }

  return <span className="p-select-wrap" data-size={size}>
    <input {...props} ref={trigger} className={('p-select ' + className).trim()} data-size={size} role="combobox"
      autoComplete="off" disabled={disabled} form={form} aria-required={required} inputMode={searchable ? undefined : 'none'}
      placeholder={open && display ? display : placeholder ?? t(searchable ? 'common.search' : 'common.select')} value={open && searchable ? query : display}
      aria-expanded={open} aria-controls={open ? id : undefined} aria-autocomplete={searchable ? 'list' : 'none'}
      aria-activedescendant={open && active >= 0 ? `${id}-${active}` : undefined}
      onFocus={event => { onFocus?.(event); selectText() }} onKeyDown={keydown}
      onClick={event => {
        onClick?.(event)
        if (event.defaultPrevented) return
        if (searchable || !open) show()
        else setOpen(false)
      }} onBlur={event => { onBlur?.(event); setOpen(false) }}
      onBeforeInput={event => { onBeforeInput?.(event); if (!searchable) event.preventDefault() }}
      onChange={event => {
        onChange?.(event)
        if (!searchable) return
        setQuery(event.currentTarget.value)
        show()
      }} />
    {multiple && selected.length ? <button type="button" aria-label={t('common.clear')} disabled={disabled}
      onMouseDown={event => event.preventDefault()} onClick={event => {
        event.preventDefault()
        onValueChange?.([])
        setQuery('')
        trigger.current?.focus()
      }}><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18" /></svg></button> : <span aria-hidden="true"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden="true"><path d="M6 9l6 6 6-6" /></svg></span>}
    {name && selected.map(option => <input key={option.value} type="hidden" name={name} form={form}
      disabled={disabled || option.disabled} value={option.value} />)}
    {open && <span id={id} ref={panel} className="p-select-panel" popover="manual" role="listbox"
      aria-multiselectable={multiple} onMouseDown={event => event.preventDefault()} onClick={event => event.preventDefault()}>
      {filtered.map((option, index) => <span id={`${id}-${index}`} key={option.value} role="option"
        aria-disabled={option.disabled} aria-selected={values.has(option.value)} data-active={active === index}
        onClick={() => choose(option)}>{option.label}</span>)}
      {!filtered.length && <span role="status">{t(options.length ? 'select.noMatch' : 'select.noOptions')}</span>}
    </span>}
  </span>
}
