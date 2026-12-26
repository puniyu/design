import enUS from '../locales/en-US.json'
import jaJP from '../locales/ja-JP.json'
import zhCN from '../locales/zh-CN.json'
import zhTW from '../locales/zh-TW.json'

import type { TranslationArgs } from './messages'

export type { TranslationArgs } from './messages'
export type TranslationKey = TranslationArgs[0]
type Params = Record<string, string | number>
type DynamicKey<K extends string> = K & (string extends K ? unknown : never)
type OpenParams<P extends Params> = P & (string extends keyof P ? unknown : never)

export interface Translate {
  (...args: TranslationArgs): string
  <P extends Params>(key: TranslationKey, params: OpenParams<P>): string
  <K extends string>(key: DynamicKey<K>, params?: Params): string
}

const messages = { 'zh-CN': zhCN, 'zh-TW': zhTW, 'en-US': enUS, 'ja-JP': jaJP }

export type Locale = keyof typeof messages

export function normalizeLocale(locale?: string): Locale {
  const [language, scriptOrRegion, region] = (locale ?? '').trim().toLowerCase().split(/[-_]/)
  if (language === 'en') return 'en-US'
  if (language === 'ja') return 'ja-JP'
  if (language !== 'zh' || scriptOrRegion === 'hans') return 'zh-CN'
  if (scriptOrRegion === 'hant') return 'zh-TW'
  const country = scriptOrRegion?.length === 4 ? region : scriptOrRegion
  return country === 'tw' || country === 'hk' || country === 'mo' ? 'zh-TW' : 'zh-CN'
}

export function resolveNumberLocale(locale: string | undefined, fallback: Locale): string {
  if (!locale) return fallback
  try {
    return Intl.NumberFormat.supportedLocalesOf(locale.replaceAll('_', '-'))[0] ?? fallback
  } catch (error) {
    if (error instanceof RangeError) return fallback
    throw error
  }
}

function lookup(value: unknown, key: string) {
  for (const part of key.split('.')) {
    if (!value || typeof value !== 'object' || !Object.hasOwn(value, part)) return
    value = (value as Record<string, unknown>)[part]
  }
  return typeof value === 'string' ? value : undefined
}

export function translate(locale: string, ...args: TranslationArgs): string
export function translate<P extends Params>(locale: string, key: TranslationKey, params: OpenParams<P>): string
export function translate<K extends string>(locale: string, key: DynamicKey<K>, params?: Params): string
export function translate(locale: string, key: string, params?: Params): string {
  const message = lookup(messages[normalizeLocale(locale)], key) ?? lookup(zhCN, key)
  if (message === undefined) return key
  if (!params) return message
  return message.replace(/\{(\w+)\}/g, (token, name) =>
    Object.hasOwn(params, name) ? String(params[name]) : token,
  )
}
