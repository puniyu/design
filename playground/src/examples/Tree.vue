<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'tree.title', group: 'group.display', order: 113 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo, demoId } from '@/locale'
import { ref } from 'vue'
import { PTree } from '@puniyu/design/vue'

const selected = ref<string | number | undefined>(demoId('tree.drafts'))
const expanded = ref<(string | number)[]>([demoId('tree.articles')])
const items = [
  { value: demoId('tree.articles'), get label() { return demo('tree.articles') }, children: [
    { value: demoId('tree.drafts'), get label() { return demo('tree.drafts') } },
    { value: demoId('tree.published'), get label() { return demo('tree.published') }, children: [
      { value: demoId('tree.travel'), get label() { return demo('tree.travel') } },
      { value: demoId('tree.dailyLife'), get label() { return demo('tree.dailyLife') } },
    ] },
  ] },
  { value: demoId('tree.favorites'), get label() { return demo('tree.favorites') } },
  { value: demoId('tree.archive'), get label() { return demo('tree.archive') }, disabled: true },
]
</script>

<template>
  <div class="sample">
    <PTree v-model="selected" v-model:expanded="expanded" :items :label="demo('tree.tableOfContents')" />
    <output>{{ demo('tree.currentFolder') }} {{ selected === undefined ? '' : demo(selected) }}</output>
  </div>
</template>

<style scoped>
.sample {
  width: min(100%, 400px);
  min-width: 0;
  display: grid;
  gap: 12px;
}
</style>

<example framework="react">
import { useState } from 'react'
import { PTree } from '@puniyu/design/react'

export default function Example() {
  const [selected, setSelected] = useState('%%js:tree.drafts%%')
  const [expanded, setExpanded] = useState(['%%js:tree.articles%%'])
  return (
    <div style={{ width: 'min(100%, 400px)', minWidth: 0, display: 'grid', gap: 12 }}>
      <PTree label="%%markup:tree.tableOfContents%%" value={selected} onValueChange={setSelected} expanded={expanded} onExpandedChange={setExpanded} items={[
        { value: '%%js:tree.articles%%', label: '%%js:tree.articles%%', children: [
          { value: '%%js:tree.drafts%%', label: '%%js:tree.drafts%%' },
          { value: '%%js:tree.published%%', label: '%%js:tree.published%%', children: [
            { value: '%%js:tree.travel%%', label: '%%js:tree.travel%%' },
            { value: '%%js:tree.dailyLife%%', label: '%%js:tree.dailyLife%%' },
          ] },
        ] },
        { value: '%%js:tree.favorites%%', label: '%%js:tree.favorites%%' },
        { value: '%%js:tree.archive%%', label: '%%js:tree.archive%%', disabled: true },
      ]} />
      <output>%%markup:tree.folderLabel%% · {selected}</output>
    </div>
  )
}
</example>

<example framework="flutter">
String selected = '%%dart:tree.drafts%%';
List<String> expanded = ['%%dart:tree.articles%%'];
// ---
ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 400),
  child: Column(mainAxisSize: MainAxisSize.min, spacing: 12, children: [
    PTree<String>(
      label: '%%dart:tree.tableOfContents%%',
      value: selected,
      expanded: expanded,
      onValueChange: (value) => setState(() => selected = value),
      onExpandedChange: (value) => setState(() => expanded = value),
      items: const [
        PTreeItem(value: '%%dart:tree.articles%%', label: '%%dart:tree.articles%%', children: [
          PTreeItem(value: '%%dart:tree.drafts%%', label: '%%dart:tree.drafts%%'),
          PTreeItem(value: '%%dart:tree.published%%', label: '%%dart:tree.published%%', children: [
            PTreeItem(value: '%%dart:tree.travel%%', label: '%%dart:tree.travel%%'),
            PTreeItem(value: '%%dart:tree.dailyLife%%', label: '%%dart:tree.dailyLife%%'),
          ]),
        ]),
        PTreeItem(value: '%%dart:tree.favorites%%', label: '%%dart:tree.favorites%%'),
        PTreeItem(value: '%%dart:tree.archive%%', label: '%%dart:tree.archive%%', disabled: true),
      ],
    ),
    Text('%%dart:tree.folderLabel%% · $selected'),
  ]),
)
</example>

<example framework="nsh">
use puniyu_design::{TreeNode, tree};

{
    let selected = signal("%%rust:tree.drafts%%");
    let expanded = signal(vec!["%%rust:tree.articles%%"]);
    view().w_full().max_w(px(400.0)).gap(px(12.0))
        .child(tree(selected, [
            TreeNode::new("%%rust:tree.articles%%", "%%rust:tree.articles%%").children([
                TreeNode::new("%%rust:tree.drafts%%", "%%rust:tree.drafts%%"),
                TreeNode::new("%%rust:tree.published%%", "%%rust:tree.published%%").children([
                    TreeNode::new("%%rust:tree.travel%%", "%%rust:tree.travel%%"), TreeNode::new("%%rust:tree.dailyLife%%", "%%rust:tree.dailyLife%%"),
                ]),
            ]),
            TreeNode::new("%%rust:tree.favorites%%", "%%rust:tree.favorites%%"),
            TreeNode::new("%%rust:tree.archive%%", "%%rust:tree.archive%%").disabled(true),
        ]).expanded(expanded).label("%%rust:tree.tableOfContents%%"))
        .child(text(move || format!("%%format:tree.folderLabel%% · {}", selected.get())))
}
</example>
