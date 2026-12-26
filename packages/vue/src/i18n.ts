import { computed, inject, unref, type InjectionKey, type Plugin, type Ref } from 'vue'
import { normalizeLocale, translate, type Translate } from '../../i18n/src'

function createContext(source?: string | Ref<string>) {
  const locale = computed(() => normalizeLocale(unref(source)))
  const t: Translate = (key: string, params?: Record<string, string | number>) =>
    translate(locale.value, key, params)
  return { t, locale }
}

const i18nKey: InjectionKey<ReturnType<typeof createContext>> = Symbol('i18n')

export function createI18n(options: { locale?: string | Ref<string> } = {}): Plugin {
  return {
    install(app) {
      app.provide(i18nKey, createContext(options.locale))
    },
  }
}

export function useI18n() {
  return inject(i18nKey, createContext, true)
}
