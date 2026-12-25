<script setup lang="ts">
import { computed, onUnmounted, provide, ref, watchEffect } from 'vue'
import Demo from '@/components/Demo/index.vue'
import Header from '@/components/Layout/Header.vue'
import Sidebar from '@/components/Layout/Sidebar.vue'
import { pages } from '@/demos'
import { componentNameKey } from '@/components/Demo/defineDemo'

const hash = ref(location.hash)
const page = computed(() => pages.find(item => item.hash === hash.value) ?? pages[0]!)
provide(componentNameKey, computed(() => 'P' + page.value.name))

watchEffect(() => {
  document.title = page.value.name + ' ' + page.value.title + ' · Puniyu Design'
})

function navigate() {
  hash.value = location.hash
}
window.addEventListener('hashchange', navigate)
onUnmounted(() => window.removeEventListener('hashchange', navigate))
</script>

<template>
  <Header />
  <div class="container layout">
    <Sidebar :pages="pages" :page="page" />
    <main>
      <h1>{{ page.name }} <span>{{ page.title }}</span></h1>
      <Demo v-if="page.kind === 'auto'" :key="page.hash" :component="page.component" v-bind="page.config" />
      <component v-else-if="page.kind === 'custom'" :is="page.demo" :key="page.hash" />
      <Demo v-else :key="page.hash" :example="page.example" :source="page.source">
        <component :is="page.demo" />
      </Demo>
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
