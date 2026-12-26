<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'collapse.title', group: 'group.display', order: 114 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PCollapse } from '@puniyu/design/vue'

const expanded = ref(['save'])
const items = [
  { value: 'save', get label() { return demo('collapse.howDoISaveA') }, get answer() { return demo('collapse.autosaveAnswer') } },
  { value: 'edit', get label() { return demo('collapse.canIEditAfterPublishing') }, get answer() { return demo('collapse.editAnswer') } },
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
    { value: 'save', label: '%%js:collapse.howDoISaveA%%', answer: '%%js:collapse.autosaveAnswer%%' },
    { value: 'edit', label: '%%js:collapse.canIEditAfterPublishing%%', answer: '%%js:collapse.editAnswer%%' },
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
        CollapseItem::new("save", "%%rust:collapse.howDoISaveA%%", || text("%%rust:collapse.autosaveAnswer%%")),
        CollapseItem::new("edit", "%%rust:collapse.canIEditAfterPublishing%%", || text("%%rust:collapse.editAnswer%%")),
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
    PCollapseItem(value: 'save', label: '%%dart:collapse.howDoISaveA%%', content: Text('%%dart:collapse.autosaveAnswer%%')),
    PCollapseItem(value: 'edit', label: '%%dart:collapse.canIEditAfterPublishing%%', content: Text('%%dart:collapse.editAnswer%%')),
  ],
))
</example>
