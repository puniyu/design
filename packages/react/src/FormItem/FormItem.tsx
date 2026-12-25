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
  const registry = useContext(FormContext)
  const id = useId()
  const [message, setMessage] = useState('')
  const revision = useRef(0)
  const pending = useRef<{ value: string, promise: Promise<boolean> } | null>(null)
  const latest = useRef(validator)
  useLayoutEffect(() => { latest.current = validator })
  function clear() {
    revision.current++
    pending.current = null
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
      let result
      try {
        result = required && !value.trim() ? `请填写${label}` : await latest.current?.(value)
      } catch {
        result = '校验失败，请重试'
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
      revision.current++
      registry?.fields.delete(id)
      if (registry) registry.version++
    }
  }, [registry, id, name, label, required, error])
  const invalid = error || message
  const description = invalid || help ? `${id}-description` : undefined
  return <div className="p-form-item" onBlur={validate} onChange={() => { clear(); void validate() }}>
    <label htmlFor={id}>{label}{required && <span aria-hidden="true"> *</span>}</label>
    {children({ id, name, required, 'aria-invalid': !!invalid, 'aria-describedby': description })}
    {description && <div id={description} className="p-form-item-description" data-error={!!invalid} aria-live="polite">{invalid || help}</div>}
  </div>
}
