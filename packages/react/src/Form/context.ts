import { createContext } from 'react'

export type Field = { validate: () => Promise<boolean>, clear: () => void }
export const FormContext = createContext<{ fields: Map<string, Field>, version: number } | null>(null)

export function nativeInvalid(el: Element | null): el is HTMLInputElement | HTMLSelectElement | HTMLTextAreaElement {
  return (el instanceof HTMLInputElement || el instanceof HTMLSelectElement || el instanceof HTMLTextAreaElement)
    && el.willValidate && !el.validity.valid
}
