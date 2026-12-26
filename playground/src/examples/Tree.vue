<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '树形控件', group: '展示', order: 113 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PTree } from '@puniyu/design/vue'

const selected = ref<string | number | undefined>('草稿')
const expanded = ref<(string | number)[]>(['文章'])
const items = [
  { value: '文章', get label() { return demo('文章') }, children: [
    { value: '草稿', get label() { return demo('草稿') } },
    { value: '已发布', get label() { return demo('已发布') }, children: [
      { value: '旅行', get label() { return demo('旅行') } },
      { value: '日常', get label() { return demo('日常') } },
    ] },
  ] },
  { value: '收藏', get label() { return demo('收藏') } },
  { value: '归档', get label() { return demo('归档') }, disabled: true },
]
</script>

<template>
  <div class="sample">
    <PTree v-model="selected" v-model:expanded="expanded" :items :label="demo('文章目录')" />
    <output>{{ demo('当前目录 ·') }} {{ selected === undefined ? '' : demo(String(selected)) }}</output>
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
  const [selected, setSelected] = useState('草稿')
  const [expanded, setExpanded] = useState(['文章'])
  return (
    <div style={{ width: 'min(100%, 400px)', minWidth: 0, display: 'grid', gap: 12 }}>
      <PTree label="文章目录" value={selected} onValueChange={setSelected} expanded={expanded} onExpandedChange={setExpanded} items={[
        { value: '文章', label: '文章', children: [
          { value: '草稿', label: '草稿' },
          { value: '已发布', label: '已发布', children: [
            { value: '旅行', label: '旅行' },
            { value: '日常', label: '日常' },
          ] },
        ] },
        { value: '收藏', label: '收藏' },
        { value: '归档', label: '归档', disabled: true },
      ]} />
      <output>当前目录 · {selected}</output>
    </div>
  )
}
</example>

<example framework="flutter">
String selected = '草稿';
List<String> expanded = ['文章'];
// ---
ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 400),
  child: Column(mainAxisSize: MainAxisSize.min, spacing: 12, children: [
    PTree<String>(
      label: '文章目录',
      value: selected,
      expanded: expanded,
      onValueChange: (value) => setState(() => selected = value),
      onExpandedChange: (value) => setState(() => expanded = value),
      items: const [
        PTreeItem(value: '文章', label: '文章', children: [
          PTreeItem(value: '草稿', label: '草稿'),
          PTreeItem(value: '已发布', label: '已发布', children: [
            PTreeItem(value: '旅行', label: '旅行'),
            PTreeItem(value: '日常', label: '日常'),
          ]),
        ]),
        PTreeItem(value: '收藏', label: '收藏'),
        PTreeItem(value: '归档', label: '归档', disabled: true),
      ],
    ),
    Text('当前目录 · $selected'),
  ]),
)
</example>

<example framework="nsh">
use puniyu_design::{TreeNode, tree};

{
    let selected = signal("草稿");
    let expanded = signal(vec!["文章"]);
    view().w_full().max_w(px(400.0)).gap(px(12.0))
        .child(tree(selected, [
            TreeNode::new("文章", "文章").children([
                TreeNode::new("草稿", "草稿"),
                TreeNode::new("已发布", "已发布").children([
                    TreeNode::new("旅行", "旅行"), TreeNode::new("日常", "日常"),
                ]),
            ]),
            TreeNode::new("收藏", "收藏"),
            TreeNode::new("归档", "归档").disabled(true),
        ]).expanded(expanded).label("文章目录"))
        .child(text(move || format!("当前目录 · {}", selected.get())))
}
</example>
