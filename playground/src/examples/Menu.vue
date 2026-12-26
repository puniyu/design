<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '导航菜单', group: '导航', order: 193 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PMenu } from '@puniyu/design/vue'

const page = ref('草稿')
const items = [
  { get label() { return demo('概览') }, value: '概览' },
  { get label() { return demo('文章') }, value: '文章', children: [
    { get label() { return demo('草稿') }, value: '草稿' },
    { get label() { return demo('已发布') }, value: '已发布' },
  ] },
  { get label() { return demo('团队设置') }, value: '团队设置', disabled: true },
]
</script>

<template>
  <PMenu v-model="page" :items :label="demo('工作区')" />
  <span aria-live="polite">{{ demo('当前页面为') }} {{ demo(page) }}</span>
</template>

<example framework="react">
import { useState } from 'react'
import { PMenu } from '@puniyu/design/react'

export default function Example() {
  const [page, setPage] = useState('草稿')
  return (
    <>
      <PMenu value={page} onValueChange={setPage} label="工作区" items={[
        { label: '概览', value: '概览' },
        { label: '文章', value: '文章', children: [
          { label: '草稿', value: '草稿' },
          { label: '已发布', value: '已发布' },
        ] },
        { label: '团队设置', value: '团队设置', disabled: true },
      ]} />
      <span aria-live="polite">当前页面为{page}</span>
    </>
  )
}
</example>

<example framework="nsh">
use puniyu_design::{TreeNode, menu};

{
    let page = signal("草稿");
    view().gap(px(12.0))
        .child(menu(page, [
            TreeNode::new("概览", "概览"),
            TreeNode::new("文章", "文章").children([
                TreeNode::new("草稿", "草稿"), TreeNode::new("已发布", "已发布"),
            ]),
            TreeNode::new("团队设置", "团队设置").disabled(true),
        ]).label("工作区"))
        .child(view().role(AccessibilityRole::Status).child(text(move || format!("当前页面为{}", page.get()))))
}
</example>

<example framework="flutter">
String page = '草稿';
// ---
Column(mainAxisSize: MainAxisSize.min, children: [
  PMenu<String>(
    label: '工作区',
    value: page,
    onChanged: (value) => setState(() => page = value),
    items: const [
      PMenuItem(label: '概览', value: '概览'),
      PMenuItem(label: '文章', value: '文章', children: [
        PMenuItem(label: '草稿', value: '草稿'),
        PMenuItem(label: '已发布', value: '已发布'),
      ]),
      PMenuItem(label: '团队设置', value: '团队设置', disabled: true),
    ],
  ),
  Semantics(liveRegion: true, child: Text('当前页面为$page')),
])
</example>
