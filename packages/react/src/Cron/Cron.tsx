import { useId, useLayoutEffect, useMemo, useRef, useState } from 'react'
import { useI18n } from '../i18n'
import { cronPresets, describeCron, detectPrecision, editField, modes, optionLabel, preview, toggleValue, type Draft } from './expression'
import { PButton } from '../Button/Button'
import { PCheckbox } from '../Checkbox/Checkbox'
import { PInput } from '../Input/Input'
import { usePopup } from '../overlay/usePopup'
import type { Sized } from '../controlProps'

type CronProps = Sized & {
  value: string
  onValueChange: (value: string) => void
  precision?: 'minute' | 'second'
  disabled?: boolean
  readOnly?: boolean
  label?: string
}

export function PCron({ value, onValueChange, precision, size = 'md', disabled = false,
  readOnly = false, label: customLabel }: CronProps) {
  const { t } = useI18n()
  const label = customLabel ?? t('cron.label')
  const id = useId()
  const [composition, setComposition] = useState<string>()
  const [previous, setPrevious] = useState(() => detectPrecision(value))
  const detected = detectPrecision(value, previous)
  if (previous !== detected) setPrevious(detected)
  const format = precision ?? detected
  const { hint, error, fields, editable, summary } = useMemo(
    () => describeCron(value, format, precision === undefined, t), [value, format, precision, t],
  )
  const locked = disabled || readOnly || composition !== undefined
  const popup = usePopup()
  const panel = useRef<HTMLDivElement>(null)
  const [draft, setDraft] = useState<Draft>()
  useLayoutEffect(() => { popup.setOpen(false) }, [value, precision, locked, popup.setOpen])
  useLayoutEffect(() => {
    if (popup.open) popup.panel.current?.querySelector<HTMLButtonElement>('button:enabled')?.focus({ preventScroll: true })
    else setDraft(undefined)
  }, [popup.open, popup.panel])
  useLayoutEffect(() => { panel.current?.focus() }, [draft?.field])
  const selected = draft?.mode === 'cron.multiple' ? new Set(draft.selected) : undefined
  const result = draft && preview(value, draft, t)
  function update(patch: Partial<Draft>) {
    if (draft) setDraft({ ...draft, ...patch })
  }
  function change(next: string) {
    if (popup.open) popup.close()
    onValueChange(next)
  }
  return <div className="p-cron p-form-item">
    <label htmlFor={id}>{label}</label>
    <PInput id={id} size={size} disabled={disabled} readOnly={readOnly} spellCheck={false}
      suffix={<PButton {...popup.button} className="p-cron-trigger" size={size} variant="ghost" disabled={locked}
        aria-label={t('cron.select', { label })} aria-haspopup="dialog" onClick={() => popup.setOpen(!popup.open)}
        onBlur={popup.dismiss}>
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" aria-hidden="true">
          <circle cx="12" cy="12" r="9" /><path d="M12 7v5l3 2" />
        </svg>
      </PButton>}
      value={composition ?? value} aria-invalid={!!error} aria-describedby={`${id}-error`}
      onCompositionStart={event => setComposition(event.currentTarget.value)}
      onCompositionEnd={event => {
        setComposition(undefined)
        if (event.currentTarget.value !== value) change(event.currentTarget.value)
      }}
      onChange={event => {
        if (composition !== undefined) setComposition(event.currentTarget.value)
        else change(event.currentTarget.value)
      }} />
    <span id={`${id}-error`} className="p-form-item-description" role="status" data-error={!!error}>{error}</span>
    {popup.open && <div id={popup.id} ref={popup.panel} popover="manual" className="p-popover p-cron-popup"
      role="dialog" tabIndex={-1} aria-label={t('cron.select', { label })} aria-describedby={`${id}-hint`} onBlur={popup.dismiss}>
      <span id={`${id}-hint`} className="p-form-item-description">{hint}</span>
      <div className="p-cron-overview">
        <span>{format === 'second' ? t('cron.secondPrecision') : t('cron.minutePrecision')}</span>
        <span>{summary}</span>
      </div>
      <div className="p-cron-fields" role="group" aria-label={t('cron.fields', { label })}>
        {fields.map(field => {
          const open = draft?.field.name === field.name
          return <PButton key={field.name} size={size} disabled={locked || !editable}
            variant={open ? 'primary' : 'secondary'} aria-expanded={open} aria-controls={open ? `${id}-editor` : undefined}
            aria-invalid={!!field.error} onClick={() => setDraft(open ? undefined : editField(field))}>
            <span>{t(field.name)}</span><code>{field.token || '—'}</code>
          </PButton>
        })}
      </div>
      {draft && result && <div className="p-cron-editor" id={`${id}-editor`} ref={panel} tabIndex={-1}
        role="group" aria-label={t('cron.edit', { name: t(draft.field.name) })}>
        <strong>{t('cron.edit', { name: t(draft.field.name) })}</strong>
        <div className="p-cron-row" role="group" aria-label={t('cron.mode')}>
          {modes.map(mode => <PButton key={mode} size={size} variant={draft.mode === mode ? 'primary' : 'secondary'}
            aria-pressed={draft.mode === mode} onClick={() => update({ mode })}>{t(mode)}</PButton>)}
        </div>
        {draft.mode === 'cron.interval' && <PCheckbox size={size} checked={draft.bounded}
          onChange={event => update({ bounded: event.target.checked })}>{t('cron.bounded')}</PCheckbox>}
        {!!result.controls.length && <div className="p-cron-row">
          {result.controls.map(({ key, label, options }) => <label key={key}>{label}
            <select className="p-input" data-size={size} value={draft[key]} onChange={event => update({ [key]: Number(event.target.value) })}>
              {options.map(n => <option key={n} value={n}>{key === 'step' ? n : optionLabel(draft.field, n, t)}</option>)}
            </select>
          </label>)}
        </div>}
        {draft.mode === 'cron.multiple' && <div className="p-cron-row" role="group" aria-label={t('cron.multiLabel', { name: t(draft.field.name) })}>
          {draft.values.map(n => <PButton key={n} size={size} variant={selected?.has(n) ? 'primary' : 'secondary'}
            aria-pressed={selected?.has(n)} onClick={() => update({ selected: toggleValue(draft.selected, n) })}>
            {optionLabel(draft.field, n, t)}
          </PButton>)}
        </div>}
        <div role="status">{t('cron.preview')} <code>{result.expression}</code>{result.error && <div>{result.error}</div>}</div>
        <div className="p-cron-row">
          <PButton size={size} disabled={!!result.error} onClick={() => {
            popup.close()
            if (result.expression !== value) onValueChange(result.expression)
          }}>{t('common.apply')}</PButton>
          <PButton size={size} variant="secondary" onClick={popup.close}>{t('common.cancel')}</PButton>
        </div>
      </div>}
      <div className="p-cron-presets" role="group" aria-label={t('cron.presets', { label })}>
        {cronPresets.map(([title, expression]) => <PButton key={title} variant="secondary" size={size}
          disabled={locked} onClick={() => change(format === 'second' ? `0 ${expression}` : expression)}>
          {t(title)}
        </PButton>)}
      </div>
    </div>}
  </div>
}
