<script setup lang="ts">
import { ref } from 'vue'

const themes = [
  { id: 'system', label: '跟随系统', path: 'M3 4h18v13H3zM12 17v3m-4 0h8' },
  { id: 'light', label: '浅色', path: 'M16 12a4 4 0 1 1-8 0 4 4 0 1 1 8 0M12 2v2m0 16v2M2 12h2m16 0h2M5 5l1.5 1.5m11 11L19 19M5 19l1.5-1.5m11-11L19 5' },
  { id: 'dark', label: '深色', path: 'M21 14A9 9 0 0 1 10 3a8 8 0 0 0 11 11Z' },
] as const
const root = document.documentElement
const theme = ref(root.dataset.theme ?? 'system')

function setTheme(id: string) {
  theme.value = id
  if (id === 'system') delete root.dataset.theme
  else root.dataset.theme = id
  try {
    if (id === 'system') localStorage.removeItem('puniyu-theme')
    else localStorage.setItem('puniyu-theme', id)
  } catch {}
}
</script>

<template>
  <div class="themes" role="group" aria-label="主题">
    <button v-for="item in themes" :key="item.id" class="tool" :title="item.label"
      :aria-label="item.label" :aria-pressed="theme === item.id" @click="setTheme(item.id)">
      <svg viewBox="0 0 24 24" aria-hidden="true"><path :d="item.path" /></svg>
    </button>
  </div>
</template>

<style scoped>
.themes {
  display: flex;
  margin-left: auto;
  padding: 3px;
  background: var(--muted);
  border-radius: 12px;
}
.tool { width: var(--target); }
.tool svg { width: 20px; height: 20px; }
@media (width < 900px) {
  .themes { --target: 44px; }
}
</style>
