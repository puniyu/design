<script setup lang="ts">
import { computed, inject, onUnmounted, ref, useTemplateRef, watch } from 'vue'
import { t } from '@/locale'
import { frameworkKey } from './definePlayground'

const props = defineProps<{ short: string, full: string, shareUrl: () => string }>()
const framework = inject(frameworkKey)!
const full = ref(false)
const snippet = computed(() => full.value ? props.full : props.short)
const git = 'https://github.com/puniyu/design.git'
const install = computed(() => {
  if (framework.value === 'nsh') return [
    `cargo add puniyu-design --git ${git}`,
    'cargo add nsh-core@=0.11.0',
    ...['macos', 'linux', 'windows'].map(os =>
      `cargo add --target 'cfg(target_os = "${os}")' --no-default-features nsh-platform-${os}@=0.11.0`),
  ].join(' && ')
  if (framework.value === 'flutter') return `flutter pub add puniyu_design --git-url=${git} --git-path=packages/flutter && flutter pub add material_ui:^1.14.0`
  return `pnpm add @puniyu/design@git+${git} && pnpm add -D sass-embedded`
})
const imports = computed(() => {
  if (framework.value === 'flutter') return props.full.split('void main()')[0]!.trim()
  if (framework.value === 'nsh') return props.full.split('#[component]')[0]!.trim()
  const lines = props.full.match(/^import .* from ['"]@puniyu\/design\/(vue|react)['"];?/gm) ?? []
  return [...new Set(lines), "import '@puniyu/design/style.scss'"].join('\n')
})
const actions = computed(() => [
  { label: t('复制安装命令', 'Copy install command', '複製安裝指令', 'インストールコマンドをコピー'), text: () => install.value },
  { label: t('复制导入', 'Copy imports', '複製匯入', 'インポートをコピー'), text: () => imports.value },
  { label: t('复制分享链接', 'Copy share link', '複製分享連結', '共有リンクをコピー'), text: props.shareUrl },
])
const code = useTemplateRef('code')
const feedback = ref('')
const manual = ref('')
let timer: number
let request = 0
function clear() {
  request++
  window.clearTimeout(timer)
  feedback.value = manual.value = ''
}
onUnmounted(clear)
watch([snippet, framework], clear)

async function copy(text: string) {
  clear()
  const id = request
  try {
    await navigator.clipboard.writeText(text)
    if (id !== request) return
    feedback.value = t('已复制', 'Copied', '已複製', 'コピーしました')
    timer = window.setTimeout(clear, 2400)
  } catch {
    if (id !== request) return
    if (text === snippet.value && code.value) window.getSelection()?.selectAllChildren(code.value)
    else manual.value = text
    feedback.value = t('请手动复制', 'Copy manually', '請手動複製', '手動でコピーしてください')
  }
}
</script>

<template>
  <div class="snippet">
    <div class="row">
      <div class="modes" role="group" :aria-label="t('示例格式', 'Example format', '範例格式', 'サンプル形式')">
        <button type="button" class="tool" :aria-pressed="!full" @click="full = false">{{ t('模板', 'Template', '範本', 'テンプレート') }}</button>
        <button type="button" class="tool" :aria-pressed="full" @click="full = true">{{ t('完整示例', 'Full example', '完整範例', '完全な例') }}</button>
      </div>
      <button type="button" class="tool" @click="copy(snippet)">
        <svg viewBox="0 0 24 24" aria-hidden="true">
          <rect x="8" y="8" width="12" height="13" rx="2" /><path d="M5 16H4V3h12v2" />
        </svg>
        {{ t('复制代码', 'Copy code', '複製程式碼', 'コードをコピー') }}
      </button>
    </div>
    <pre><code ref="code">{{ snippet }}</code></pre>
    <div class="row actions">
      <button v-for="action in actions" :key="action.label" type="button" class="tool" @click="copy(action.text())">{{ action.label }}</button>
      <span class="caption" role="status">{{ feedback }}</span>
    </div>
    <pre v-if="manual"><code>{{ manual }}</code></pre>
  </div>
</template>

<style scoped>
.modes { flex-wrap: wrap; }
.actions { justify-content: flex-start; margin-top: 12px; }
.actions > .tool { margin: 0; }
</style>
