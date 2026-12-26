import { useI18n } from '../i18n'
import { useId, useLayoutEffect, useRef, useState } from 'react'
import { PButton } from '../Button/Button'

type UploadProps = {
  request: (file: File, signal: AbortSignal) => Promise<void>
  multiple?: boolean
  accept?: string
  maxSize?: number
  disabled?: boolean
}
type Problem =
  | ['upload.format', { name: string; accept: string }]
  | ['upload.size', { name: string; size: number }]

type Entry = {
  id: number
  file: File
  status: 'upload.pending' | 'upload.uploading' | 'upload.success' | 'upload.failure' | 'upload.cancelled'
}

export function PUpload({ request, multiple, accept, maxSize, disabled }: UploadProps) {
  const { t } = useI18n()
  const picker = useRef<HTMLInputElement>(null)
  const choose = useRef<HTMLButtonElement>(null)
  const errorId = useId()
  const nextId = useRef(0)
  const [errors, setErrors] = useState<Problem[]>([])
  const [entries, setEntries] = useState<Entry[]>([])
  const [active] = useState(() => new Map<number, AbortController>())
  useLayoutEffect(() => () => {
    active.forEach(controller => controller.abort())
    active.clear()
  }, [active])

  function selectFiles() {
    const input = picker.current
    if (!input?.files?.length || disabled) return
    const rules = accept?.toLowerCase().split(',').map(rule => rule.trim()).filter(Boolean)
    const problems: Problem[] = []
    const added: Entry[] = []
    for (const file of input.files) {
      const type = file.type.toLowerCase()
      if (rules?.length && !rules.some(rule => {
        if (rule.startsWith('.')) return file.name.toLowerCase().endsWith(rule)
        if (rule.endsWith('/*')) return type.startsWith(rule.slice(0, -1))
        return type === rule
      })) {
        problems.push(['upload.format', { name: file.name, accept: accept ?? '' }])
      } else if (maxSize !== undefined && file.size > maxSize) {
        problems.push(['upload.size', { name: file.name, size: maxSize }])
      } else {
        added.push({ id: nextId.current++, file, status: 'upload.pending' })
        if (!multiple) break
      }
    }
    input.value = ''
    setErrors(problems)
    if (!added.length) return
    if (!multiple) {
      active.forEach(controller => controller.abort())
      active.clear()
    }
    setEntries(previous => multiple ? [...previous, ...added] : added)
  }
  function update(id: number, status: Entry['status']) {
    setEntries(previous => previous.map(entry => entry.id === id ? { ...entry, status } : entry))
  }
  async function upload({ id, file }: Entry, button: HTMLButtonElement) {
    if (disabled || active.has(id)) return
    const controller = new AbortController()
    active.set(id, controller)
    update(id, 'upload.uploading')
    try {
      await request(file, controller.signal)
      if (controller.signal.aborted) return
      if (button === document.activeElement) button.closest('li')?.querySelectorAll('button')[1]?.focus()
      update(id, 'upload.success')
    } catch {
      if (!controller.signal.aborted) update(id, 'upload.failure')
    } finally {
      if (!controller.signal.aborted) active.delete(id)
    }
  }
  function dismiss(id: number) {
    const previous = document.activeElement
    const controller = active.get(id)
    if (controller) {
      controller.abort()
      active.delete(id)
      update(id, 'upload.cancelled')
    } else {
      setEntries(previous => previous.filter(entry => entry.id !== id))
    }
    queueMicrotask(() => {
      if (document.activeElement === previous || document.activeElement === document.body) choose.current?.focus()
    })
  }
  return <div className="p-upload">
    <input ref={picker} hidden type="file" multiple={multiple} accept={accept} disabled={disabled} onChange={selectFiles} />
    <PButton ref={choose} variant="secondary" disabled={disabled || (!multiple && entries.some(entry => entry.status === 'upload.uploading'))}
      aria-invalid={!!errors.length} aria-describedby={errors.length ? errorId : undefined} onClick={() => picker.current?.click()}>{t('upload.choose')}</PButton>
    <div id={errorId} role="alert">{errors.map((text, i) => <div key={i} className="p-upload__error">{t(...text)}</div>)}</div>
    <ul aria-label={t('upload.selected')} aria-live="polite" aria-relevant="all">
      {entries.map(entry => {
        const busy = entry.status === 'upload.uploading'
        const failed = entry.status === 'upload.failure'
        const action = failed ? t('common.retry') : t('upload.upload')
        return <li key={entry.id}>
          <span className="p-upload__name">{entry.file.name}</span>
          <span className={failed ? 'p-upload__error' : undefined}>{t(entry.status)}</span>
          {entry.status !== 'upload.success' && <PButton size="sm" disabled={disabled} loading={busy}
            aria-label={t(failed ? 'upload.retryFile' : 'upload.uploadFile', { name: entry.file.name })} onClick={event => upload(entry, event.currentTarget)}>{action}</PButton>}
          <PButton size="sm" variant="ghost" disabled={disabled} aria-label={t(busy ? 'upload.cancelFile' : 'upload.removeFile', { name: entry.file.name })}
            onClick={() => dismiss(entry.id)}>{busy ? t('common.cancel') : t('common.remove')}</PButton>
        </li>
      })}
    </ul>
  </div>
}
