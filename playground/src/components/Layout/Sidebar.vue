<script setup lang="ts">
import { computed, ref, useTemplateRef, watch } from 'vue'
import type { CatalogPage } from '@/examples'
import FrameworkSwitch from './FrameworkSwitch.vue'

const framework = defineModel<string>('framework', { required: true })
const props = defineProps<{ frameworks: string[], pages: CatalogPage[], page: CatalogPage }>()

const query = ref('')
const groups = computed(() => {
  const search = query.value.trim().toLowerCase()
  const result = new Map<string, CatalogPage[]>()
  for (const item of props.pages) {
    if (!item.name.toLowerCase().includes(search) && !item.title.includes(search)) continue
    const group = result.get(item.group)
    if (group) group.push(item)
    else result.set(item.group, [item])
  }
  return result
})

const expanded = ref(false)
const toggle = useTemplateRef('toggle')
function closeMenu() {
  if (!expanded.value) return
  expanded.value = false
  toggle.value?.focus()
}

watch(() => props.page, closeMenu)
</script>

<template>
  <nav aria-label="组件导航" @keydown.esc="closeMenu">
    <button ref="toggle" class="tool toggle" :aria-expanded="expanded" aria-controls="catalog"
      @click="expanded = !expanded">
      组件 · {{ page.name }} {{ page.title }}
      <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 9 6 6 6-6" /></svg>
    </button>
    <div id="catalog" :class="{ expanded }">
      <FrameworkSwitch v-model:framework="framework" :frameworks />
      <input v-model="query" type="search" placeholder="搜索组件" aria-label="搜索组件">
      <div class="links">
        <section v-for="[group, items] in groups" :key="group" :aria-label="group">
          <h2>{{ group }}</h2>
          <a v-for="item in items" :key="item.hash" :href="item.hash"
            :aria-current="page === item ? 'page' : undefined" @click="closeMenu">
            {{ item.name }} <small>{{ item.title }}</small>
          </a>
        </section>
        <p v-if="!groups.size" role="status">没有匹配的组件</p>
      </div>
    </div>
  </nav>
</template>

<style scoped>
:is(input, a):focus-visible { outline: 2px solid var(--focus); outline-offset: 2px; }
nav { position: sticky; top: 24px; align-self: start; }
.toggle { display: none; }
#catalog { display: flex; flex-direction: column; gap: 12px; max-height: calc(100dvh - 112px); }
input {
  box-sizing: border-box;
  width: 100%;
  min-height: var(--target);
  padding-inline: 12px;
  border: 1px solid var(--p-border-control);
  border-radius: 8px;
  background: var(--surface);
  color: inherit;
  font: inherit;
}
input::placeholder { color: var(--p-foreground-secondary); opacity: 1; }
.links { overflow-y: auto; padding: 4px; margin: 4px -4px -4px; }
section + section { margin-top: 24px; }
h2, p { color: var(--secondary); font-size: 13px; margin: 0 12px 8px; }
a {
  display: flex;
  align-items: center;
  gap: 8px;
  min-height: max(40px, var(--target));
  padding-inline: 12px;
  border-radius: 8px;
  color: inherit;
  text-decoration: none;
  font-weight: 500;
}
small { color: var(--secondary); font-size: 12px; font-weight: 400; }
a:hover { background: var(--hover); }
a[aria-current] {
  background: light-dark(#fdf0f5, #332830);
  color: var(--accent);
  font-weight: 600;
}
a[aria-current]::after {
  content: '';
  margin-left: auto;
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: currentColor;
}
@media (width < 900px) {
  nav { position: static; --target: 44px; }
  .toggle {
    display: flex;
    justify-content: space-between;
    width: 100%;
    padding-inline: 12px;
    background: var(--surface);
    border: 1px solid var(--line);
  }
  .toggle[aria-expanded='true'] svg { transform: rotate(180deg); }
  #catalog { max-height: 60dvh; margin-top: 12px; }
  #catalog:not(.expanded) { display: none; }
  input { font-size: 16px; }
}
</style>
