<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'table.title', group: 'group.display', order: 111 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { PTable } from '@puniyu/design/vue'

const rows = [
  { id: 1, get title() { return demo('table.springPhotographyGuide') }, get author() { return demo('table.lin') }, views: 1280 },
  { id: 2, get title() { return demo('table.cityWalks') }, get author() { return demo('table.yao') }, views: 362 },
  { id: 3, get title() { return demo('table.morningByTheSea') }, get author() { return demo('table.lin') }, views: 856 },
]
const columns = [
  { key: 'title', get label() { return demo('table.articles') }, sortable: true },
  { key: 'author', get label() { return demo('table.author') } },
  { key: 'views', get label() { return demo('table.views') }, sortable: true, numeric: true },
] as const
</script>

<template>
  <PTable class="sample" :rows :columns row-key="id" :label="demo('table.articleStatistics')">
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
    { id: 1, title: '%%js:table.springPhotographyGuide%%', author: '%%js:table.lin%%', views: 1280 },
    { id: 2, title: '%%js:table.cityWalks%%', author: '%%js:table.yao%%', views: 362 },
    { id: 3, title: '%%js:table.morningByTheSea%%', author: '%%js:table.lin%%', views: 856 },
  ]
  return <div style={{ width: 'min(100%, 560px)', minWidth: 0 }}>
    <PTable rows={rows} rowKey="id" label="%%markup:table.articleStatistics%%" columns={[
      { key: 'title', label: '%%js:table.articles%%', sortable: true },
      { key: 'author', label: '%%js:table.author%%' },
      { key: 'views', label: '%%js:table.views%%', sortable: true, numeric: true },
    ]} renderCell={(row, column, value) => column.key === 'views' ? row.views.toLocaleString() : value} />
  </div>
}
</example>

<example framework="flutter">
Builder(builder: (context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 560),
    child: PTable<(int, String, String, int)>(
      label: '%%dart:table.articleStatistics%%',
      rows: const [
        (1, '%%dart:table.springPhotographyGuide%%', '%%dart:table.lin%%', 1280),
        (2, '%%dart:table.cityWalks%%', '%%dart:table.yao%%', 362),
        (3, '%%dart:table.morningByTheSea%%', '%%dart:table.lin%%', 856),
      ],
      rowKey: (row) => row.$1,
      columns: [
        PTableColumn(key: 'title', label: '%%dart:table.articles%%', value: (row) => row.$2, sortable: true),
        PTableColumn(key: 'author', label: '%%dart:table.author%%', value: (row) => row.$3),
        PTableColumn(key: 'views', label: '%%dart:table.views%%', value: (row) => row.$4, sortable: true, numeric: true),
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
    let rows = [("%%rust:table.springPhotographyGuide%%", "%%rust:table.lin%%", 1280), ("%%rust:table.cityWalks%%", "%%rust:table.yao%%", 362), ("%%rust:table.morningByTheSea%%", "%%rust:table.lin%%", 856)];
    table(rows, [
        TableColumn::new("%%rust:table.articles%%", |r: &Article| r.0.into()).sort_by(|a, b| a.0.cmp(b.0)),
        TableColumn::new("%%rust:table.author%%", |r: &Article| r.1.into()),
        TableColumn::new("%%rust:table.views%%", |r: &Article| {
            if r.2 < 1000 { r.2.to_string() } else { format!("{},{:03}", r.2 / 1000, r.2 % 1000) }
        }).numeric(true).sort_by(|a, b| a.2.cmp(&b.2)),
    ]).label("%%rust:table.articleStatistics%%")
}
</example>
