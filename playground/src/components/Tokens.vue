<script setup lang="ts">
import { ref, useTemplateRef, watch } from 'vue'
import { locale, t } from '@/locale'

const light = useTemplateRef('light')
const dark = useTemplateRef('dark')
const tokens = ref<{ name: string, values: string[] }[]>([])
watch([locale, light, dark], () => {
  if (!light.value || !dark.value) return
  const styles = [getComputedStyle(light.value), getComputedStyle(dark.value)]
  const names = new Set(styles.flatMap(style => Array.from(style).filter(name => name.startsWith('--p-'))))
  tokens.value = Array.from(names).sort().map(name => ({
    name, values: styles.map(style => style.getPropertyValue(name).trim()),
  }))
}, { flush: 'post' })

const copied = ref('')
const failed = ref(false)
async function copy(value: string) {
  copied.value = ''
  failed.value = false
  try {
    await navigator.clipboard.writeText(value)
    copied.value = value
  } catch {
    failed.value = true
  }
}
</script>

<template>
  <div ref="light" :lang="locale" data-theme="light" hidden />
  <div ref="dark" :lang="locale" data-theme="dark" hidden />
  <p role="status">
    <template v-if="failed">{{ t('复制失败', 'Copy failed', '複製失敗', 'コピーに失敗しました') }}</template>
    <template v-else-if="copied">{{ t('已复制', 'Copied', '已複製', 'コピーしました') }} {{ copied }}</template>
    <template v-else>{{ t('点击名称或值复制', 'Click a name or value to copy', '點擊名稱或值複製', '名前または値をクリックしてコピー') }}</template>
  </p>
  <table>
    <thead>
      <tr>
        <th scope="col">{{ t('变量', 'Token', '變數', '変数') }}</th>
        <th scope="col">{{ t('浅色', 'Light', '淺色', 'ライト') }}</th>
        <th scope="col">{{ t('深色', 'Dark', '深色', 'ダーク') }}</th>
      </tr>
    </thead>
    <tbody>
      <tr v-for="token in tokens" :key="token.name">
        <th scope="row"><button @click="copy(token.name)">{{ token.name }}</button></th>
        <td v-for="(value, index) in token.values" :key="index">
          <button @click="copy(value)">
            <span v-if="value.startsWith('#') || value.startsWith('rgb')" :style="{ background: value }" />
            {{ value }}
          </button>
        </td>
      </tr>
    </tbody>
  </table>
</template>

<style scoped>
p { overflow-wrap: anywhere; color: var(--secondary); }
table { table-layout: fixed; width: 100%; border-collapse: collapse; background: var(--surface); }
th, td { padding: 4px; text-align: left; border-bottom: 1px solid var(--line); }
thead th { position: sticky; top: 0; background: var(--muted); padding-block: 12px; }
button {
  position: relative;
  isolation: isolate;
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  align-items: center;
  width: 100%;
  min-height: var(--p-size-touch);
  text-align: left;
  overflow-wrap: anywhere;
  font: 13px/1.5 var(--p-font-mono);
  background: transparent;
  border: none;
  border-radius: 8px;
  color: inherit;
  cursor: pointer;
  user-select: text;
}
button:hover::before {
  content: '';
  position: absolute;
  inset: 0;
  margin: auto;
  height: 32px;
  border-radius: var(--p-radius-sm);
  background: var(--hover);
  pointer-events: none;
  z-index: -1;
}
button:focus-visible { outline: 2px solid var(--focus); outline-offset: 2px; }
span { width: 24px; height: 24px; border: 1px solid var(--line); border-radius: 6px; }
</style>
