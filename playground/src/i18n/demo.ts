import { computed, ref, watch, type ComputedRef, type Ref } from 'vue'
import type { Values } from '@/components/Playground/definePlayground'
import zhCN from './demo/zh-CN.json'
import zhTW from './demo/zh-TW.json'
import enUS from './demo/en-US.json'
import jaJP from './demo/ja-JP.json'

const dictionaries: Record<string, typeof zhCN> = {
  'zh-CN': zhCN,
  'zh-TW': zhTW,
  'en-US': enUS,
  'ja-JP': jaJP,
}

const phrases = new RegExp('(?<![一-龥])(?:' + Object.keys(zhCN).sort((a, b) => b.length - a.length)
  .map(key => key.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join('|') + ')(?![一-龥])', 'g')

export function translateDemo(text: string, locale: string): string {
  const dictionary = dictionaries[locale]
  if (!dictionary) return text
  return text.replace(phrases, key => dictionary[key as keyof typeof zhCN] ?? key)
}

export function translateDemoCode(source: string, locale: string): string {
  const code = source.replace(/^import \{ demo \} from '@\/locale'\n/gm, '')
    .replace(/\{\{ demo\('([^']*)'\) \}\}/g, '$1')
    .replace(/:([\w-]+)="demo\('([^']*)'\)"/g, '$1="$2"')
    .replace(/\bdemo\(String\((\w+)\)\)/g, 'String($1)')
    .replace(/\bdemo\(([^()]+)\)/g, '$1')
  return translateDemo(code.replace(/第 ([^<>\n]{1,24}) (页|章)/g, '第$2前缀 $1 $2'), locale)
}

export function useDemoDefault<T extends object, K extends keyof T>(state: Ref<T>, key: K, sample: () => T[K]) {
  let edited = false
  watch(() => state.value[key], () => { edited = true }, { flush: 'sync' })
  function reset() {
    state.value[key] = sample()
    edited = false
  }
  watch(sample, () => { if (!edited) reset() }, { flush: 'sync' })
  return reset
}

export function useDemoPresets(source: ComputedRef<readonly { label: string, values: Values }[]>, defaults: () => Values, key = 'text') {
  const marker = Symbol()
  const selected = ref(-1)
  const values = ref<Values>(defaults())
  const reset = useDemoDefault(values, key, () => source.value[selected.value]?.values[key] ?? defaults()[key])
  const presets = computed(() => source.value.map(({ label, values }, index) => ({ label, values: { ...values, [marker]: index } })))
  const state = computed({
    get: () => values.value,
    set: (next: Values & { [marker]?: number }) => {
      const { [marker]: index, ...fields } = next
      values.value = fields
      if (index !== undefined) {
        selected.value = index
        reset()
      }
    },
  })
  function clear() {
    selected.value = -1
    reset()
  }
  return { presets, state, reset: clear }
}
