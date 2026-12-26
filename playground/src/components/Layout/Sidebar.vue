<script setup lang="ts">
import { computed, ref, useTemplateRef, watch } from 'vue'
import { t } from '@/locale'
import type { CatalogPage } from '@/examples'
import FrameworkSwitch from './FrameworkSwitch.vue'

const framework = defineModel<string>('framework', { required: true })
const props = defineProps<{ frameworks: string[], pages: CatalogPage[], page: CatalogPage }>()

const query = defineModel<string>('query', { required: true })
const placeholder = computed(() => t('搜索组件或分组', 'Search components or groups', '搜尋元件或分組', 'コンポーネントやグループを検索'))
const groupsByLanguage: Record<string, [string, string, string, string]> = {
  基础: ['基础', 'Basics', '基礎', '基本'],
  布局: ['布局', 'Layout', '佈局', 'レイアウト'],
  表单: ['表单', 'Forms', '表單', 'フォーム'],
  展示: ['展示', 'Display', '展示', '表示'],
  反馈: ['反馈', 'Feedback', '回饋', 'フィードバック'],
  导航: ['导航', 'Navigation', '導覽', 'ナビゲーション'],
  浮层: ['浮层', 'Overlays', '浮層', 'オーバーレイ'],
  设计: ['设计', 'Design', '設計', 'デザイン'],
}
function groupLabel(group: string) {
  const names = groupsByLanguage[group]
  return names ? t(...names) : group
}
const groups = computed(() => {
  const search = query.value.trim().toLowerCase()
  const result = new Map<string, CatalogPage[]>()
  for (const item of props.pages) {
    if (![item.name, item.title, item.group, ...groupsByLanguage[item.group] ?? []].some(value => value?.toLowerCase().includes(search))) continue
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

const input = useTemplateRef('input')
const links = useTemplateRef('links')
function onKey(event: KeyboardEvent) {
  if (event.isComposing || event.keyCode === 229) return
  const searching = event.target === input.value
  if (event.key === 'Escape') {
    if (query.value) {
      event.preventDefault()
      query.value = ''
      input.value?.focus()
    } else closeMenu()
    return
  }
  const results = Array.from(links.value?.querySelectorAll('a') ?? [])
  const index = results.findIndex(link => link === event.target)
  if (!searching && index < 0) return
  if (event.key === 'Enter' && searching) {
    event.preventDefault()
    results[0]?.click()
  } else if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
    event.preventDefault()
    const next = event.key === 'ArrowDown' ? index + 1 : searching ? results.length - 1 : index - 1
    const target = results[next] ?? input.value
    target?.focus()
  }
}

watch(() => props.page, closeMenu)
</script>

<template>
  <nav :aria-label="t('组件导航', 'Component navigation', '元件導覽', 'コンポーネント一覧')" @keydown="onKey">
    <button ref="toggle" class="tool toggle" :aria-expanded="expanded" aria-controls="catalog"
      @click="expanded = !expanded">
      {{ t('组件', 'Components', '元件', 'コンポーネント') }} · {{ page.name }} {{ page.title }}
      <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 9 6 6 6-6" /></svg>
    </button>
    <div id="catalog" :class="{ expanded }">
      <FrameworkSwitch v-model:framework="framework" :frameworks />
      <input ref="input" v-model="query" type="search" :placeholder :aria-label="placeholder" aria-controls="results">
      <div id="results" ref="links" class="links">
        <section v-for="[group, items] in groups" :key="group" :aria-label="groupLabel(group)">
          <h2>{{ groupLabel(group) }}</h2>
          <a v-for="item in items" :key="item.hash" :href="item.hash"
            :aria-current="page === item ? 'page' : undefined" @click="closeMenu">
            {{ item.name }} <small>{{ item.title }}</small>
          </a>
        </section>
        <p v-if="!groups.size" role="status">{{ t('没有匹配的组件', 'No matching components', '沒有符合的元件', '一致するコンポーネントはありません') }}</p>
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
  position: relative;
  isolation: isolate;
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
a:hover:not([aria-current])::before {
  content: '';
  position: absolute;
  inset: 3px 4px;
  border-radius: var(--p-radius-sm);
  background: var(--hover);
  pointer-events: none;
  z-index: -1;
}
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
  nav { position: static; --target: var(--p-size-touch); }
  .toggle {
    overflow-wrap: anywhere;
    display: flex;
    justify-content: space-between;
    width: 100%;
    padding-inline: 12px;
    background: var(--surface);
    border: 1px solid var(--line);
  }
  .toggle[aria-expanded='true'] svg { transform: rotate(180deg); }
  #catalog { max-height: max(260px, 60dvh); margin-top: 12px; }
  #catalog:not(.expanded) { display: none; }
  input { font-size: 16px; }
}
</style>
