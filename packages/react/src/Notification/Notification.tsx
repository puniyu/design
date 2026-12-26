import { useCallback, useLayoutEffect, useRef, useState, type ReactNode } from 'react'
import { PButton } from '../Button/Button'
import { useI18n } from '../i18n'

export type NotificationProps = {
  title: string
  duration?: number
  onClose?: () => void
  children?: ReactNode
  action?: ReactNode
}

export function PNotification({ title, duration = 0, onClose, children, action }: NotificationProps) {
  const { t } = useI18n()
  const [closed, setClosed] = useState(false)
  const [hovered, setHovered] = useState(false)
  const [focused, setFocused] = useState(false)
  const callback = useRef(onClose)
  useLayoutEffect(() => { callback.current = onClose }, [onClose])
  const close = useCallback(() => {
    setClosed(true)
    callback.current?.()
  }, [])
  const remaining = useRef(duration)
  useLayoutEffect(() => { remaining.current = duration }, [duration])
  useLayoutEffect(() => {
    if (closed || duration <= 0 || hovered || focused) return
    const started = performance.now()
    const timer = window.setTimeout(close, remaining.current)
    return () => {
      window.clearTimeout(timer)
      remaining.current -= performance.now() - started
    }
  }, [closed, duration, hovered, focused, close])

  if (closed) return null
  return (
    <div className="p-notification" onMouseEnter={() => setHovered(true)} onMouseLeave={() => setHovered(false)}
      onFocus={() => setFocused(true)} onBlur={() => setFocused(false)}>
      <div>
        <div role="status">
          <strong>{title}</strong>
          <div>{children}</div>
        </div>
        {action != null && <div className="p-notification__action">{action}</div>}
      </div>
      <PButton variant="ghost" aria-label={t('overlay.closeNotification')} onClick={close}>
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
          <path d="M6 6l12 12M18 6 6 18" />
        </svg>
      </PButton>
    </div>
  )
}
