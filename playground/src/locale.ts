import { ref, watchEffect } from 'vue'
import { translateDemo } from './i18n/demo'
import zhCN from './i18n/locales/zh-CN.json'
import enUS from './i18n/locales/en-US.json'
import zhTW from './i18n/locales/zh-TW.json'
import jaJP from './i18n/locales/ja-JP.json'

const locales = ['zh-CN', 'en-US', 'zh-TW', 'ja-JP'] as const
type Locale = typeof locales[number]
const messages: Record<Locale, Record<string, string>> = {
  'zh-CN': zhCN,
  'en-US': enUS,
  'zh-TW': zhTW,
  'ja-JP': jaJP,
}

export const locale = ref<Locale>('zh-CN')
try {
  const saved = localStorage.getItem('puniyu-locale')
  locale.value = locales.find(value => value === saved) ?? 'zh-CN'
} catch {}

watchEffect(() => {
  document.documentElement.lang = locale.value
  try { localStorage.setItem('puniyu-locale', locale.value) } catch {}
})

export function t(key: string): string {
  return messages[locale.value][key] ?? key
}

export function demo(text: string): string {
  return translateDemo(text, locale.value)
}

export function matchesDemo(text: string, search: string): boolean {
  return text.toLowerCase().includes(search) || locales.some(lang => translateDemo(text, lang).toLowerCase().includes(search))
}
