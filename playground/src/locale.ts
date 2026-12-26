import { ref, watchEffect } from 'vue'

const locales = ['zh-CN', 'en-US', 'zh-TW', 'ja-JP'] as const
type Locale = typeof locales[number]
export const locale = ref<Locale>('zh-CN')
try {
  const saved = localStorage.getItem('puniyu-locale')
  locale.value = locales.find(value => value === saved) ?? 'zh-CN'
} catch {}

watchEffect(() => {
  document.documentElement.lang = locale.value
  try { localStorage.setItem('puniyu-locale', locale.value) } catch {}
})

export function t(zh: string, en: string, tw: string, ja: string): string {
  return { 'zh-CN': zh, 'en-US': en, 'zh-TW': tw, 'ja-JP': ja }[locale.value]
}
