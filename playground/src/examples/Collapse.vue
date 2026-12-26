<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '折叠面板', group: '展示', order: 114 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PCollapse } from '@puniyu/design/vue'

const expanded = ref(['save'])
const items = [
  { value: 'save', get label() { return demo('如何保存草稿？') }, get answer() { return demo('编辑时会自动保存，也可以按下保存按钮。') } },
  { value: 'edit', get label() { return demo('发布后还能修改吗？') }, get answer() { return demo('在已发布列表中打开文章，选择编辑即可。') } },
]
</script>

<template>
  <PCollapse v-model="expanded" class="sample" :items multiple>
    <template #default="{ item }">{{ item.answer }}</template>
  </PCollapse>
</template>

<style scoped>
.sample {
  width: min(100%, 400px);
  min-width: 0;
}
</style>

<example framework="react">
import { useState } from 'react'
import { PCollapse } from '@puniyu/design/react'

export default function Example() {
  const [expanded, setExpanded] = useState(['save'])
  const items = [
    { value: 'save', label: '如何保存草稿？', answer: '编辑时会自动保存，也可以按下保存按钮。' },
    { value: 'edit', label: '发布后还能修改吗？', answer: '在已发布列表中打开文章，选择编辑即可。' },
  ]
  return <div style={{ width: 'min(100%, 400px)', minWidth: 0 }}>
    <PCollapse items={items} multiple value={expanded} onValueChange={setExpanded}
      renderContent={item => item.answer} />
  </div>
}
</example>

<example framework="nsh">
use puniyu_design::{CollapseItem, collapse};

{
    let expanded = signal(vec!["save"]);
    view().w_full().max_w(px(400.0)).child(collapse(expanded, [
        CollapseItem::new("save", "如何保存草稿？", || text("编辑时会自动保存，也可以按下保存按钮。")),
        CollapseItem::new("edit", "发布后还能修改吗？", || text("在已发布列表中打开文章，选择编辑即可。")),
    ]).multiple(true))
}
</example>

<example framework="flutter">
List<String> expanded = ['save'];
// ---
SizedBox(width: 400, child: PCollapse<String>(
  value: expanded,
  multiple: true,
  onChanged: (value) => setState(() => expanded = value),
  items: const [
    PCollapseItem(value: 'save', label: '如何保存草稿？', content: Text('编辑时会自动保存，也可以按下保存按钮。')),
    PCollapseItem(value: 'edit', label: '发布后还能修改吗？', content: Text('在已发布列表中打开文章，选择编辑即可。')),
  ],
))
</example>
