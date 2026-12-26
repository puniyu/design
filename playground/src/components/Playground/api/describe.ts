import { locale } from '@/locale'
import enUS from './locales/en-US.json'
import jaJP from './locales/ja-JP.json'
import zhCN from './locales/zh-CN.json'
import zhTW from './locales/zh-TW.json'

const dictionaries = { 'zh-CN': zhCN, 'zh-TW': zhTW, 'en-US': enUS, 'ja-JP': jaJP }

export function describe(name: string, kind: string, component: string) {
  const messages = dictionaries[locale.value]
  const labels: Record<string, string> = messages.labels
  const key = name.replace(/^(options\.|on(?=[A-Z_]))/, '').replaceAll('_', '').toLowerCase()
  if (component === 'PCron' && key === 'precision') {
    return messages.cronPrecision
  }
  if (component === 'PCron' && ['modelvalue', 'value', 'update:modelvalue', 'valuechange', 'changed'].includes(key)) {
    return messages.cronValue
  }
  if (key === 'modelvalue' && /Dialog|Drawer/.test(component)) return messages.labels.open
  if (key === 'rows') return component === 'PTable' ? messages.tableRows : messages.visibleRows
  if (key.startsWith('update:')) return messages.updateValue
  if (key === 'options' && component === 'PToast') return messages.toastOptions
  if (key === 'value' && ['PText', 'PTypography'].includes(component)) return messages.labels.text
  const aliases: Record<string, string> = {
    orientation: 'direction', kind: 'type', nodes: 'items', elementref: 'ref', defaultchecked: 'checked',
    modelvalue: 'value', initialvalue: 'defaultvalue', child: 'default', children: 'default',
    changed: 'change', valuechange: 'change', pressed: 'click', press: 'click', submitted: 'submit', 'toast(message)': 'message',
  }
  const label = labels[aliases[key] ?? key]
  if (label) return label
  if (kind === 'events') return messages.eventCallback
  const template = kind === 'slots' ? messages.customContent : messages.setProperty
  const displayName = locale.value === 'en-US'
    ? name.replace(/_/g, ' ').replace(/([a-z])([A-Z])/g, '$1 $2').toLowerCase()
    : name
  return template.replace('{name}', displayName)
}
