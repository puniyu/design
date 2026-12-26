import { ref, watchEffect } from 'vue'
import { translateDemo, type DemoKey } from './i18n/demo'
import zhCN from './i18n/locales/zh-CN.json'
import enUS from './i18n/locales/en-US.json'
import zhTW from './i18n/locales/zh-TW.json'
import jaJP from './i18n/locales/ja-JP.json'

const locales = ['zh-CN', 'en-US', 'zh-TW', 'ja-JP'] as const
type Locale = typeof locales[number]
const messages: Record<Locale, typeof zhCN> = {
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

export function t(key: keyof typeof zhCN): string {
  return messages[locale.value][key]
}

export function demoId(key: DemoKey): string {
  return key
}

export function demo(key: string | number): string {
  return translateDemo(String(key), locale.value)
}

export function matchesDemo(text: string, search: string): boolean {
  return locales.some(lang => translateDemo(text, lang).toLowerCase().includes(search))
}
