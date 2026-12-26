import { createContext, useContext, useMemo, type ReactNode } from 'react'
import { normalizeLocale, translate, type Translate, type Locale } from '../../i18n/src'

const LocaleContext = createContext<Locale>('zh-CN')

export function I18nProvider({ locale, children }: { locale: string; children?: ReactNode }) {
  return <LocaleContext.Provider value={normalizeLocale(locale)}>{children}</LocaleContext.Provider>
}

export function useI18n() {
  const locale = useContext(LocaleContext)
  return useMemo(() => {
    const t: Translate = (key: string, params?: Record<string, string | number>) =>
      translate(locale, key, params)
    return { t, locale }
  }, [locale])
}
