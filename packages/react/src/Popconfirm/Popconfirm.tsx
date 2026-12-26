import { useLayoutEffect, useRef } from 'react'
import { PButton } from '../Button/Button'
import { useI18n } from '../i18n'
import { type ButtonProps, usePopup } from '../overlay/usePopup'

export function PPopconfirm({ title, onConfirm, onCancel,
  onClick, onBlur, onMouseDown, ...props }: ButtonProps & {
  title: string
  onConfirm?: () => void
  onCancel?: () => void
}) {
  const { t } = useI18n()
  const { id, panel, open, setOpen, close, dismiss, button } = usePopup()
  const cancel = useRef<HTMLButtonElement>(null)
  useLayoutEffect(() => { if (open) cancel.current?.focus({ preventScroll: true }) }, [open])
  return <>
    <PButton {...props} {...button} aria-haspopup="dialog"
      onMouseDown={event => { onMouseDown?.(event); if (open) event.preventDefault() }}
      onBlur={event => { onBlur?.(event); dismiss(event) }}
      onClick={event => { onClick?.(event); if (!event.defaultPrevented) setOpen(!open) }} />
    {open && <div id={id} ref={panel} popover="manual" className="p-popconfirm" role="dialog"
      aria-labelledby={`${id}-title`} onBlur={dismiss}>
      <strong id={`${id}-title`}>{title}</strong>
      <div onMouseDown={event => event.preventDefault()}>
        <PButton ref={cancel} size="sm" variant="secondary" onClick={() => { close(); onCancel?.() }}>{t('common.cancel')}</PButton>
        <PButton size="sm" onClick={() => { close(); onConfirm?.() }}>{t('common.confirm')}</PButton>
      </div>
    </div>}
  </>
}
