<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '表格', group: '展示', order: 111 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { PTable } from '@puniyu/design/vue'

const rows = [
  { id: 1, get title() { return demo('春日摄影指南') }, get author() { return demo('小林') }, views: 1280 },
  { id: 2, get title() { return demo('城市漫步') }, get author() { return demo('阿遥') }, views: 362 },
  { id: 3, get title() { return demo('海边的清晨') }, get author() { return demo('小林') }, views: 856 },
]
const columns = [
  { key: 'title', get label() { return demo('文章') }, sortable: true },
  { key: 'author', get label() { return demo('作者') } },
  { key: 'views', get label() { return demo('阅读量') }, sortable: true, numeric: true },
] as const
</script>

<template>
  <PTable class="sample" :rows :columns row-key="id" :label="demo('文章统计')">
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

<example framework="flutter">
Builder(builder: (context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 560),
    child: PTable<(int, String, String, int)>(
      label: '文章统计',
      rows: const [
        (1, '春日摄影指南', '小林', 1280),
        (2, '城市漫步', '阿遥', 362),
        (3, '海边的清晨', '小林', 856),
      ],
      rowKey: (row) => row.$1,
      columns: [
        PTableColumn(key: 'title', label: '文章', value: (row) => row.$2, sortable: true),
        PTableColumn(key: 'author', label: '作者', value: (row) => row.$3),
        PTableColumn(key: 'views', label: '阅读量', value: (row) => row.$4, sortable: true, numeric: true),
      ],
      renderCell: (row, column, value) => Text(column.numeric
          ? MaterialLocalizations.of(context).formatDecimal(row.$4)
          : '$value'),
    ),
  ))
</example>

<example framework="nsh">
use puniyu_design::{TableColumn, table};

{
    type Article = (&'static str, &'static str, u32);
    let rows = [("春日摄影指南", "小林", 1280), ("城市漫步", "阿遥", 362), ("海边的清晨", "小林", 856)];
    table(rows, [
        TableColumn::new("文章", |r: &Article| r.0.into()).sort_by(|a, b| a.0.cmp(b.0)),
        TableColumn::new("作者", |r: &Article| r.1.into()),
        TableColumn::new("阅读量", |r: &Article| {
            if r.2 < 1000 { r.2.to_string() } else { format!("{},{:03}", r.2 / 1000, r.2 % 1000) }
        }).numeric(true).sort_by(|a, b| a.2.cmp(&b.2)),
    ]).label("文章统计")
}
</example>
