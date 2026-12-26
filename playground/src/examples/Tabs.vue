<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '标签页', group: '导航', order: 190 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PTabs } from '@puniyu/design/vue'

const active = ref('drafts')
const items = [
  { get label() { return demo('草稿') }, value: 'drafts' },
  { get label() { return demo('待审核') }, value: 'review', disabled: true },
  { get label() { return demo('已发布') }, value: 'published' },
]
const drafts = ['春日散步路线', '周末读书笔记']
const published = ['山间旅行日记']
</script>

<template>
  <PTabs v-model="active" :items :label="demo('文章状态')">
    <template #default="{ item }">
      <ul>
        <li v-for="title in item.value === 'drafts' ? drafts : published" :key="title">{{ demo(title) }}</li>
      </ul>
    </template>
  </PTabs>
</template>

<example framework="react">
import { useState } from 'react'
import { PTabs } from '@puniyu/design/react'

export default function Example() {
  const [active, setActive] = useState('drafts')
  const items = [
    { label: '草稿', value: 'drafts' },
    { label: '待审核', value: 'review', disabled: true },
    { label: '已发布', value: 'published' },
  ]
  const drafts = ['春日散步路线', '周末读书笔记']
  const published = ['山间旅行日记']
  return (
    <PTabs items={items} label="文章状态" value={active} onValueChange={setActive}
      renderPanel={item => <ul>
        {(item.value === 'drafts' ? drafts : published).map(title => <li key={title}>{title}</li>)}
      </ul>} />
  )
}
</example>

<example framework="nsh">
use puniyu_design::{NavigationItem, tabs};

{
    let active = signal("drafts");
    tabs(active, [
        NavigationItem::new("drafts", "草稿"),
        NavigationItem::new("review", "待审核").disabled(true),
        NavigationItem::new("published", "已发布"),
    ]).label("文章状态").panel(|item| {
        if item == "drafts" {
            view().child(text("春日散步路线")).child(text("周末读书笔记"))
        } else {
            view().child(text("山间旅行日记"))
        }
    })
}
</example>

<example framework="flutter">
String active = 'drafts';
// ---
PTabs<String>(
  value: active,
  label: '文章状态',
  items: const [
    PNavigationItem(label: '草稿', value: 'drafts'),
    PNavigationItem(label: '待审核', value: 'review', disabled: true),
    PNavigationItem(label: '已发布', value: 'published'),
  ],
  onChanged: (value) => setState(() => active = value),
  panelBuilder: (item) => item.value == 'drafts'
      ? const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('春日散步路线'), Text('周末读书笔记'),
        ])
      : const Text('山间旅行日记'),
)
</example>
