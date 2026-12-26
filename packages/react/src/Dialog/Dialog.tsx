import { useId, useLayoutEffect, useRef, type ComponentPropsWithoutRef, type KeyboardEvent } from 'react'
import { PButton } from '../Button/Button'
import { useI18n } from '../i18n'
import { focusable, showDialog, type Content, renderContent } from '../overlay/content'

export type DialogProps = Omit<ComponentPropsWithoutRef<'dialog'>, 'children' | 'open'> & {
  open: boolean
  onOpenChange: (open: boolean) => void
  title: string
  beforeClose?: () => boolean | void | Promise<boolean | void>
  children?: Content
  footer?: Content
}

export function PDialog({ open, onOpenChange, title, beforeClose, children, footer, className = '',
  onKeyDown, onCancel, onSubmit, onClose, ...props }: DialogProps) {
  const { t } = useI18n()
  const id = useId()
  const dialog = useRef<HTMLDialogElement>(null)
  const pending = useRef<symbol | null>(null)
  useLayoutEffect(() => {
    const element = dialog.current!
    const restore = open && !element.open ? showDialog(element) : undefined
    return () => {
      pending.current = null
      if (element.open) element.close()
      restore?.()
    }
  }, [open])

  async function close() {
    if (!open || pending.current) return
    const request = Symbol()
    pending.current = request
    try {
      let result = beforeClose?.()
      if (typeof result === 'object') result = await result
      if (result !== false && pending.current === request) onOpenChange(false)
    } catch {
      return
    } finally {
      if (pending.current === request) pending.current = null
    }
  }

  function keydown(event: KeyboardEvent<HTMLDialogElement>) {
    onKeyDown?.(event)
    if (event.defaultPrevented || event.nativeEvent.isComposing || !(event.target instanceof Element) ||
      event.target.closest('dialog') !== event.currentTarget) return
    if (event.key === 'Escape') {
      event.preventDefault()
      close()
    }
    if (event.key !== 'Tab') return
    const controls = focusable(event.currentTarget)
    const active = event.currentTarget.ownerDocument.activeElement
    if (active === event.currentTarget || active === (event.shiftKey ? controls[0] : controls.at(-1))) {
      event.preventDefault()
      const target = event.shiftKey ? controls.at(-1) : controls[0]
      target?.focus()
    }
  }

  return <dialog {...props} ref={dialog} className={('p-dialog ' + className).trim()} aria-labelledby={id}
    onKeyDown={keydown} onCancel={event => {
      onCancel?.(event)
      if (event.defaultPrevented || event.target !== event.currentTarget) return
      event.preventDefault()
      close()
    }} onClose={event => {
      onClose?.(event)
      if (open && event.target === event.currentTarget && !event.currentTarget.open) onOpenChange(false)
    }} onSubmit={event => {
      onSubmit?.(event)
      const form = event.target
      if (event.defaultPrevented || !(form instanceof HTMLFormElement) || form.closest('dialog') !== event.currentTarget) return
      const method = (event.nativeEvent as SubmitEvent).submitter?.getAttribute('formmethod') ?? form.method
      if (method.toLowerCase() !== 'dialog') return
      event.preventDefault()
      close()
    }}>
    <header className="p-dialog-header">
      <h2 id={id}>{title}</h2>
      <PButton variant="ghost" aria-label={t('common.close')} onClick={close}>
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
          <path d="M6 6l12 12M18 6 6 18" />
        </svg>
      </PButton>
    </header>
    {renderContent(children, close)}
    {footer != null && <footer className="p-dialog-footer">{renderContent(footer, close)}</footer>}
  </dialog>
}
