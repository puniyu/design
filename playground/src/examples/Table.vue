<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '表格', group: '展示', order: 111 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { PTable } from '@puniyu/design/vue'

const rows = [
  { id: 1, title: '春日摄影指南', author: '小林', views: 1280 },
  { id: 2, title: '城市漫步', author: '阿遥', views: 362 },
  { id: 3, title: '海边的清晨', author: '小林', views: 856 },
]
const columns = [
  { key: 'title', label: '文章', sortable: true },
  { key: 'author', label: '作者' },
  { key: 'views', label: '阅读量', sortable: true, numeric: true },
] as const
</script>

<template>
  <PTable class="sample" :rows :columns row-key="id" label="文章统计">
    <template #cell="{ column, row, value }">
      {{ column.key === 'views' ? row.views.toLocaleString() : value }}
    </template>
  </PTable>
</template>

<style scoped>
.sample {
  width: min(100%, 560px);
  min-width: 0;
}
</style>

<example framework="react">
import { PTable } from '@puniyu/design/react'

export default function Example() {
  const rows = [
    { id: 1, title: '春日摄影指南', author: '小林', views: 1280 },
    { id: 2, title: '城市漫步', author: '阿遥', views: 362 },
    { id: 3, title: '海边的清晨', author: '小林', views: 856 },
  ]
  return <div style={{ width: 'min(100%, 560px)', minWidth: 0 }}>
    <PTable rows={rows} rowKey="id" label="文章统计" columns={[
      { key: 'title', label: '文章', sortable: true },
      { key: 'author', label: '作者' },
      { key: 'views', label: '阅读量', sortable: true, numeric: true },
    ]} renderCell={(row, column, value) => column.key === 'views' ? row.views.toLocaleString() : value} />
  </div>
}
</example>
