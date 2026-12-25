import type { InjectionKey } from 'vue'

export function isNativeInvalid(control: Element | null): control is HTMLInputElement | HTMLSelectElement | HTMLTextAreaElement {
  return (control instanceof HTMLInputElement || control instanceof HTMLSelectElement || control instanceof HTMLTextAreaElement)
    && control.willValidate && !control.validity.valid
}

export interface FormField {
  validate: () => Promise<boolean>
  clearValidate: () => void
  control: () => HTMLElement | null
}

export const formKey: InjectionKey<{
  readonly model: Record<string, unknown>
  register: (field: FormField) => () => void
  invalidate: () => void
}> = Symbol('form')
