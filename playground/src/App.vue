<script setup lang="ts">
import { computed, onUnmounted, provide, ref, shallowRef, watch, watchEffect } from 'vue'
import Playground from '@/components/Playground/index.vue'
import Header from '@/components/Layout/Header.vue'
import Sidebar from '@/components/Layout/Sidebar.vue'
import { t } from '@/locale'
import { pages as examplesPages, type CatalogPage } from '@/examples'
import { componentNameKey, examplesKey, frameworkKey } from '@/components/Playground/definePlayground'

const pages: CatalogPage[] = [...examplesPages, {
  name: 'Tokens', hash: '#tokens', group: '设计', order: 0, custom: true,
  get title() { return t('设计变量', 'Design tokens', '設計變數', 'デザイントークン') },
  load: () => import('@/components/Tokens.vue'),
}]

function readFramework() {
  return new URLSearchParams(location.search).get('framework') ?? 'vue'
}

const requested = ref(readFramework())
function switchFramework(value: string) {
  const url = new URL(location.href)
  if (value === 'vue') url.searchParams.delete('framework')
  else url.searchParams.set('framework', value)
  history.replaceState(history.state, '', url)
  requested.value = value
}

function readQuery() {
  return new URLSearchParams(location.search).get('q') ?? ''
}
const query = ref(readQuery())
function search(value: string) {
  const url = new URL(location.href)
  if (value) url.searchParams.set('q', value)
  else url.searchParams.delete('q')
  history.replaceState(history.state, '', url)
  query.value = value
}

const hash = ref(location.hash)
const page = computed(() => pages.find(item => item.hash === hash.value) ?? pages[0]!)
const content = shallowRef<Awaited<ReturnType<typeof page.value.load>>>()
const failed = ref(false)
watch(page, async (current, _, onCleanup) => {
  let active = true
  onCleanup(() => { active = false })
  content.value = undefined
  failed.value = false
  try {
    const result = await current.load()
    if (active) content.value = result
  } catch (error) {
    if (!active) return
    console.error(error)
    failed.value = true
  }
}, { immediate: true })
const examples = computed(() => content.value?.default.examples ?? {})
const frameworks = ['vue', 'react', 'nsh', 'flutter']
const framework = computed(() => frameworks.includes(requested.value) ? requested.value : 'vue')
provide(examplesKey, examples)
provide(frameworkKey, framework)
provide(componentNameKey, computed(() => 'P' + page.value.name))

watchEffect(() => {
  document.title = page.value.name + ' ' + page.value.title + ' · Puniyu Design'
})

function reload() {
  location.reload()
}

function navigate() {
  requested.value = readFramework()
  query.value = readQuery()
  hash.value = location.hash
}
window.addEventListener('hashchange', navigate)
window.addEventListener('popstate', navigate)
onUnmounted(() => {
  window.removeEventListener('hashchange', navigate)
  window.removeEventListener('popstate', navigate)
})
</script>

<template>
  <Header />
  <div class="container layout">
    <Sidebar :pages :page :query @update:query="search" :frameworks :framework @update:framework="switchFramework" />
    <main :key="page.hash">
      <h1>{{ page.name }} <span>{{ page.title }}</span></h1>
      <p v-if="failed" role="alert">{{ t('加载失败', 'Loading failed', '載入失敗', '読み込みに失敗しました') }} <a href="" @click.prevent="reload">{{ t('重新加载', 'Reload', '重新載入', '再読み込み') }}</a></p>
      <p v-else-if="!content" role="status">{{ t('正在加载…', 'Loading…', '載入中…', '読み込み中…') }}</p>
      <component v-else-if="page.custom" :is="content.default" />
      <Playground v-else v-bind="content.snippets">
        <component :is="content.default" />
      </Playground>
    </main>
  </div>
</template>

<style scoped>
.layout {
  display: grid;
  grid-template-columns: 224px minmax(0, 1fr);
  gap: clamp(28px, 3vw, 48px);
  padding-block: 32px 64px;
}
h1 { overflow-wrap: anywhere; margin-top: 0; }
@media (width < 900px) {
  .layout { grid-template-columns: minmax(0, 1fr); gap: 24px; padding-block: 16px 40px; }
}
</style>
