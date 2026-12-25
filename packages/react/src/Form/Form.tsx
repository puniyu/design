import { useLayoutEffect, useRef, useState, type ComponentPropsWithRef, type FormEvent } from 'react'
import { type Field, FormContext, nativeInvalid } from './context'

type FormProps = Omit<ComponentPropsWithRef<'form'>, 'onSubmit'> & {
  onSubmit?: (data: FormData) => void | Promise<void>
}

export function PForm({ onSubmit, onReset, onChange, className, ...props }: FormProps) {
  const [registry] = useState(() => ({ fields: new Map<string, Field>(), version: 0 }))
  const busy = useRef(false)
  useLayoutEffect(() => () => { registry.version++ }, [registry])
  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    if (busy.current) return
    busy.current = true
    try {
      const form = event.currentTarget
      const version = ++registry.version
      const submitter = (event.nativeEvent as SubmitEvent).submitter
      const data = new FormData(form, submitter)
      const invalid = new Set<string>()
      await Promise.all(Array.from(registry.fields, async ([id, field]) => {
        if (!await field.validate()) invalid.add(id)
      }))
      if (version !== registry.version) return
      for (const el of Array.from(form.elements)) {
        if (el instanceof HTMLElement && invalid.has(el.id)) {
          el.focus()
          return
        }
        if (nativeInvalid(el)) {
          el.reportValidity()
          return
        }
      }
      if (invalid.size || ((submitter instanceof HTMLButtonElement || submitter instanceof HTMLInputElement) && submitter.form !== form)) return
      const before = Array.from(data.entries())
      const after = Array.from(new FormData(form, submitter).entries())
      if (before.length !== after.length || before.some(([key, value], i) => {
        const next = after[i]?.[1]
        return key !== after[i]?.[0] || (value !== next && !(value instanceof File && next instanceof File && !value.name && !next.name))
      })) return
      await onSubmit?.(data)
    } finally {
      busy.current = false
    }
  }
  return <FormContext.Provider value={registry}>
    <form {...props} className={['p-form', className].filter(Boolean).join(' ')} noValidate onSubmit={submit}
      onChange={event => { registry.version++; onChange?.(event) }}
      onReset={event => {
        onReset?.(event)
        if (event.defaultPrevented) return
        registry.version++
        registry.fields.forEach(field => field.clear())
      }} />
  </FormContext.Provider>
}
