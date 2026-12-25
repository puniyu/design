<script setup lang="ts">
import { computed, onUnmounted, provide, ref, watchEffect } from 'vue'
import Playground from '@/components/Playground/index.vue'
import Header from '@/components/Layout/Header.vue'
import Sidebar from '@/components/Layout/Sidebar.vue'
import { pages } from '@/examples'
import { componentNameKey, examplesKey, frameworkKey } from '@/components/Playground/definePlayground'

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

const hash = ref(location.hash)
const page = computed(() => pages.find(item => item.hash === hash.value) ?? pages[0]!)
const examples = computed(() => page.value.examples)
const frameworks = computed(() => ['vue', ...Object.keys(examples.value)])
const framework = computed(() => frameworks.value.includes(requested.value) ? requested.value : 'vue')
provide(examplesKey, examples)
provide(frameworkKey, framework)
provide(componentNameKey, computed(() => 'P' + page.value.name))

watchEffect(() => {
  document.title = page.value.name + ' ' + page.value.title + ' · Puniyu Design'
})

function navigate() {
  requested.value = readFramework()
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
    <Sidebar :pages="pages" :page="page" :frameworks :framework @update:framework="switchFramework" />
    <main :key="page.hash">
      <h1>{{ page.name }} <span>{{ page.title }}</span></h1>
      <component v-if="page.custom" :is="page.demo" />
      <Playground v-else v-bind="page.snippets">
        <component :is="page.demo" />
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
h1 { margin-top: 0; }
@media (width < 900px) {
  .layout { grid-template-columns: minmax(0, 1fr); gap: 24px; padding-block: 16px 40px; }
}
</style>
