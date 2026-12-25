import type { ComputedRef, InjectionKey } from 'vue'

export const componentNameKey: InjectionKey<ComputedRef<string>> = Symbol()

type Option = string | number
export type Control = Option | boolean | readonly Option[]
  | { options: readonly Option[], default: Option }
  | { default: number, min: number, max: number }

export type Values = Record<string, string | number | boolean>

export type Size = typeof sizes.options[number]

export type DemoMeta = { title: string, group: string, order?: number, custom?: boolean }
export type DemoOptions = DemoMeta & {
  controls?: Record<string, Control>
  props?: Values
  staticProps?: Values
  content?: string | ((values: Values) => string)
  text?: string
  slots?: { default?: string }
  presets?: readonly { label: string, values: Values }[]
  previewPresets?: boolean
}

export function defineDemo({ props, staticProps, controls, slots, ...options }: DemoOptions) {
  return {
    ...options,
    text: options.text ?? slots?.default,
    props: { ...staticProps, ...props },
    controls: { ...props, ...controls },
  }
}

export function normalizeControls(controls: Record<string, Control>, props: Values = {}) {
  return Object.entries(controls).map(([key, control]) => {
    const value = props[key]
    if (typeof control !== 'object') return { key, value: value ?? control }
    if ('min' in control) return { key, value: value ?? control.default, range: control }
    const options = 'options' in control ? control.options : control
    return { key, options, value: value ?? ('default' in control ? control.default : options[0] ?? '') }
  })
}

export function controlDefaults(fields: ReturnType<typeof normalizeControls>, text?: string): Values {
  const result: Values = {}
  if (text !== undefined) result.text = text
  for (const field of fields) result[field.key] = field.value
  return result
}

export const sizes = { options: ['sm', 'md', 'lg'], default: 'md' } as const
export const variants = ['neutral', 'accent', 'info', 'success', 'warning', 'danger'] as const
