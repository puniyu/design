import { useI18n } from '../i18n'
import { useContext, useId, useLayoutEffect, useRef, useState, type ReactNode } from 'react'
import { FormContext, nativeInvalid } from '../Form/context'

type FormItemProps = {
  name: string
  label: string
  required?: boolean
  help?: string
  error?: string
  validator?: (value: string) => string | void | Promise<string | void>
  children: (field: {
    id: string
    name: string
    required: boolean
    'aria-invalid': boolean
    'aria-describedby': string | undefined
  }) => ReactNode
}

export function PFormItem({ name, label, required = false, help, error, validator, children }: FormItemProps) {
  const { t } = useI18n()
  const registry = useContext(FormContext)
  const id = useId()
  const [message, setMessage] = useState<string | { key: 'form.required' | 'form.failed' }>('')
  const revision = useRef(0)
  const pending = useRef<{ value: string, promise: Promise<boolean> } | null>(null)
  const latest = useRef(validator)
  useLayoutEffect(() => { latest.current = validator })
  function cancelPending() {
    revision.current++
    pending.current = null
  }
  function clear() {
    cancelPending()
    setMessage('')
  }
  function validate() {
    const element = document.getElementById(id)
    function read() {
      if (element instanceof HTMLInputElement && ['radio', 'checkbox'].includes(element.type) && !element.checked) return ''
      return element && 'value' in element ? String(element.value) : ''
    }
    const value = read()
    if (pending.current?.value === value) return pending.current.promise
    const version = ++revision.current
    async function check() {
      if (element?.matches(':disabled')) {
        setMessage('')
        return true
      }
      if (error) return false
      let result: typeof message | void
      try {
        result = required && !value.trim() ? { key: 'form.required' } : await latest.current?.(value)
      } catch {
        result = { key: 'form.failed' }
      }
      if (version !== revision.current || document.getElementById(id) !== element || read() !== value) return false
      const text = element?.matches(':disabled') ? '' : result || (nativeInvalid(element) ? element.validationMessage : '')
      setMessage(text)
      return !text
    }
    const promise = check().finally(() => {
      if (version === revision.current) pending.current = null
    })
    pending.current = { value, promise }
    return promise
  }
  useLayoutEffect(() => {
    clear()
    registry?.fields.set(id, { validate, clear })
    if (registry) registry.version++
    return () => {
      cancelPending()
      registry?.fields.delete(id)
      if (registry) registry.version++
    }
  }, [registry, id, name, required, error])
  useLayoutEffect(() => {
    if (pending.current) {
      cancelPending()
      if (registry) registry.version++
    }
  }, [registry, label])
  const invalid = error || (typeof message === 'string' ? message : message.key === 'form.required' ? t(message.key, { label }) : t(message.key))
  const description = invalid || help ? `${id}-description` : undefined
  return <div className="p-form-item" onBlur={validate} onChange={() => { clear(); void validate() }}>
    <label htmlFor={id}>{label}{required && <span aria-hidden="true"> *</span>}</label>
    {children({ id, name, required, 'aria-invalid': !!invalid, 'aria-describedby': description })}
    {description && <div id={description} className="p-form-item-description" data-error={!!invalid} aria-live="polite">{invalid || help}</div>}
  </div>
}
