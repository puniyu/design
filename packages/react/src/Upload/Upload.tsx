import { useId, useLayoutEffect, useRef, useState } from 'react'
import { PButton } from '../Button/Button'

type UploadProps = {
  request: (file: File, signal: AbortSignal) => Promise<void>
  multiple?: boolean
  accept?: string
  maxSize?: number
  disabled?: boolean
}
type Entry = {
  id: number
  file: File
  status: '待上传' | '上传中' | '上传成功' | '上传失败' | '已取消'
}

export function PUpload({ request, multiple, accept, maxSize, disabled }: UploadProps) {
  const picker = useRef<HTMLInputElement>(null)
  const choose = useRef<HTMLButtonElement>(null)
  const errorId = useId()
  const nextId = useRef(0)
  const [errors, setErrors] = useState<string[]>([])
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
    const problems: string[] = []
    const added: Entry[] = []
    for (const file of input.files) {
      const type = file.type.toLowerCase()
      if (rules?.length && !rules.some(rule => {
        if (rule.startsWith('.')) return file.name.toLowerCase().endsWith(rule)
        if (rule.endsWith('/*')) return type.startsWith(rule.slice(0, -1))
        return type === rule
      })) {
        problems.push(`${file.name} 格式不支持，请选择 ${accept}`)
      } else if (maxSize !== undefined && file.size > maxSize) {
        problems.push(`${file.name} 过大，请选择不超过 ${maxSize} 字节的文件`)
      } else {
        added.push({ id: nextId.current++, file, status: '待上传' })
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
    update(id, '上传中')
    try {
      await request(file, controller.signal)
      if (controller.signal.aborted) return
      if (button === document.activeElement) button.closest('li')?.querySelectorAll('button')[1]?.focus()
      update(id, '上传成功')
    } catch {
      if (!controller.signal.aborted) update(id, '上传失败')
    } finally {
      if (!controller.signal.aborted) active.delete(id)
    }
  }
  function dismiss(id: number) {
    const controller = active.get(id)
    if (controller) {
      controller.abort()
      active.delete(id)
      update(id, '已取消')
    } else {
      setEntries(previous => previous.filter(entry => entry.id !== id))
    }
    requestAnimationFrame(() => choose.current?.focus())
  }
  return <div className="p-upload">
    <input ref={picker} hidden type="file" multiple={multiple} accept={accept} disabled={disabled} onChange={selectFiles} />
    <PButton ref={choose} variant="secondary" disabled={disabled || (!multiple && entries.some(entry => entry.status === '上传中'))}
      aria-invalid={!!errors.length} aria-describedby={errors.length ? errorId : undefined} onClick={() => picker.current?.click()}>选择文件</PButton>
    <div id={errorId} role="alert">{errors.map((text, i) => <div key={i} className="p-upload__error">{text}</div>)}</div>
    <ul aria-label="已选文件" aria-live="polite" aria-relevant="all">
      {entries.map(entry => {
        const busy = entry.status === '上传中'
        const failed = entry.status === '上传失败'
        const action = failed ? '重试' : '上传'
        return <li key={entry.id}>
          <span className="p-upload__name">{entry.file.name}</span>
          <span className={failed ? 'p-upload__error' : undefined}>{entry.status}</span>
          {entry.status !== '上传成功' && <PButton size="sm" disabled={disabled} loading={busy}
            aria-label={`${action} ${entry.file.name}`} onClick={event => upload(entry, event.currentTarget)}>{action}</PButton>}
          <PButton size="sm" variant="ghost" disabled={disabled} aria-label={`${busy ? '取消上传' : '移除'} ${entry.file.name}`}
            onClick={() => dismiss(entry.id)}>{busy ? '取消' : '移除'}</PButton>
        </li>
      })}
    </ul>
  </div>
}
