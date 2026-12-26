<script setup lang="ts">
import { computed, inject, shallowRef, watch } from 'vue'
import { t } from '@/locale'
import { componentNameKey, frameworkKey } from './definePlayground'
import type { Row } from './api/plugin'
import { describe } from './api/describe'

type Metadata = Record<string, Row[]>
const modules = import.meta.glob<Metadata>('../../examples/*.vue', { query: '?component-api', import: 'default' })
const component = inject(componentNameKey)!
const framework = inject(frameworkKey)!
const metadata = shallowRef<Metadata>()
const failed = shallowRef(false)
watch(component, async (name, _, cleanup) => {
  let active = true
  cleanup(() => { active = false })
  metadata.value = undefined
  failed.value = false
  const load = modules['../../examples/' + name.slice(1) + '.vue']
  try {
    const result = await load?.()
    if (active) metadata.value = result ?? {}
  } catch {
    if (active) failed.value = true
  }
}, { immediate: true })

const groups = computed(() => {
  const rows = metadata.value?.[framework.value] ?? []
  const titles = {
    props: t('props'),
    events: t('eventsAndCallbacks'),
    slots: t('slotsAndContent'),
  }
  const factories = new Set(rows.map(row => row.factory))
  return [...factories].flatMap(factory => Object.entries(titles).map(([kind, title]) => ({
    key: factory + ':' + kind,
    title: factory ? factory + ' · ' + title : title,
    rows: rows.filter(row => row.kind === kind && row.factory === factory),
  }))).filter(group => group.rows.length)
})
</script>

<template>
  <section class="api" aria-label="API">
    <h2>API</h2>
    <p v-if="failed || (metadata && !groups.length)" role="status">
      {{ t('apiInformationUnavailable') }}
    </p>
    <table v-for="group in groups" :key="group.key">
      <caption>{{ group.title }}</caption>
      <thead>
        <tr>
          <th scope="col">{{ t('name') }}</th>
          <th scope="col">{{ t('type') }}</th>
          <th scope="col">{{ t('default') }}</th>
          <th scope="col">{{ t('description') }}</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="item in group.rows" :key="item.name">
          <th scope="row"><code>{{ item.name }}</code></th>
          <td :data-label="t('type')"><code>{{ item.type }}</code></td>
          <td :data-label="t('default')"><code>{{ item.required ? t('required') : item.initial ?? '—' }}</code></td>
          <td>
            <span v-if="item.positional">{{ t('positionalArgument') }} · </span>
            {{ describe(item.name, item.kind, component) }}
          </td>
        </tr>
      </tbody>
    </table>
  </section>
</template>

<style scoped>
.api { min-width: 0; margin-block: 32px; container-type: inline-size; }
table { width: 100%; table-layout: fixed; border-collapse: collapse; font-size: 14px; }
caption { text-align: start; font-weight: 600; padding-block: 20px 10px; }
th, td { text-align: start; vertical-align: top; overflow-wrap: anywhere; padding: 10px 12px; border-bottom: 1px solid var(--line); }
thead { background: var(--muted); color: var(--secondary); }
th { font-weight: 500; }
th:nth-child(2) { width: 30%; }
th:nth-child(3) { width: 18%; }
code { font: 13px/1.6 var(--p-font-mono); }
@container (max-width: 580px) {
  table, caption, tbody { display: block; }
  thead { position: absolute; clip-path: inset(50%); width: 1px; height: 1px; overflow: hidden; }
  tbody tr { display: block; padding-block: 10px; border-bottom: 1px solid var(--line); }
  tbody th, td { display: block; border: 0; padding: 3px 0; }

  tbody th code { font-weight: 600; }
  td[data-label] { display: grid; grid-template-columns: 28% 1fr; }
  td[data-label]::before { content: attr(data-label); color: var(--secondary); }
}
</style>
