import { useEffect, useState, type ReactPortal } from 'react'
import { createPortal } from 'react-dom'
import { PAlert } from '../Alert/Alert'
import { PButton } from '../Button/Button'
import { useI18n } from '../i18n'
import { icons } from '../icons'

export type ToastOptions = { type?: keyof typeof icons; duration?: number }
type Notice = { message: string; type: keyof typeof icons; duration: number; target: HTMLElement }
type Notify = (message: string, options: ToastOptions) => void
let notify: Notify | undefined

export function toast(message: string, options: ToastOptions = {}) {
  if (typeof window !== 'undefined') notify?.(message, options)
}

function ToastClose({ onClick }: { onClick: () => void }) {
  const { t } = useI18n()
  return (
    <PButton variant="ghost" size="sm" aria-label={t('overlay.closeToast')} onClick={onClick}>
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
        <path d="M6 6l12 12M18 6 6 18" />
      </svg>
    </PButton>
  )
}

export function PToast() {
  const [portal, setPortal] = useState<ReactPortal | null>(null)

  useEffect(() => {
    const queue: Notice[] = []
    let current: Notice | undefined
    let timer: number | undefined
    let remaining = 0
    let started = 0
    let hovered = false
    let focused = false

    function resume() {
      if (hovered || focused || timer !== undefined || !current || current.duration <= 0) return
      started = performance.now()
      timer = window.setTimeout(dismiss, remaining)
    }

    function pause() {
      if (timer === undefined) return
      window.clearTimeout(timer)
      timer = undefined
      remaining -= performance.now() - started
    }

    function clear() {
      pause()
      current?.target.removeEventListener('close', clear)
      current = undefined
      queue.length = 0
      hovered = focused = false
      setPortal(null)
    }

    function dismiss() {
      pause()
      const next = queue.shift()
      if (!next) return clear()
      current = next
      remaining = next.duration
      setPortal(createPortal(
        <div className="p-toast"
          onMouseEnter={() => { hovered = true; pause() }}
          onMouseLeave={() => { hovered = false; resume() }}
          onFocus={() => { focused = true; pause() }}
          onBlur={() => { focused = false; resume() }}>
          <PAlert type={next.type}>{next.message}</PAlert>
          <ToastClose onClick={dismiss} />
        </div>, next.target,
      ))
      resume()
    }

    const host: Notify = (message, { type = 'info', duration = 3000 }) => {
      const dialog = document.activeElement?.closest<HTMLDialogElement>('dialog[open]')
      const target = dialog ?? document.body
      if (current && current.target !== target) clear()
      queue.push({ message, type, duration, target })
      if (!current) {
        dialog?.addEventListener('close', clear)
        dismiss()
      }
    }
    notify = host
    return () => {
      if (notify === host) notify = undefined
      clear()
    }
  }, [])

  return portal
}
