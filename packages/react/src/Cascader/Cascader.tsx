import { useI18n } from '../i18n'
import { type TreeItem } from '../Tree/Tree'
import { type Value } from '../types'
import { type Sized } from '../controlProps'

export function PCascader<T extends Value>({ options, value, onValueChange, label: customLabel, size = 'md',
  disabled, required, name, form, id }: Sized & {
  options: readonly TreeItem<T>[]
  value: readonly T[]
  onValueChange?: (value: T[]) => void
  label?: string
  disabled?: boolean
  required?: boolean
  name?: string
  form?: string
  id?: string
}) {
  const { t } = useI18n()
  const label = customLabel ?? t('select.cascader')
  const result = []
  let choices = options
  while (true) {
    const index = choices.findIndex(item => item.value === value[result.length])
    result.push({ choices, index })
    const children = choices[index]?.children
    if (!children?.length) break
    choices = children
  }
  return <div className="p-cascader" role="group" aria-label={label}>
    {result.map(({ choices, index }, level) => (
      <select key={level} id={level === 0 ? id : undefined} className="p-select" data-size={size}
        aria-label={t('select.level', { label, level: level + 1 })} disabled={disabled} required={required} form={form}
        name={index >= 0 ? name : undefined} value={choices[index]?.value ?? ''}
        onChange={event => {
          const path = value.slice(0, level)
          const item = choices[event.currentTarget.selectedIndex - 1]
          if (item) path.push(item.value)
          onValueChange?.(path)
        }}>
        <option value="">{t('common.select')}</option>
        {choices.map(item => <option key={item.value} value={item.value} disabled={item.disabled}>{item.label}</option>)}
      </select>
    ))}
  </div>
}
