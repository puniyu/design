<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '标签页', group: '导航', order: 190 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { ref } from 'vue'
import { PTabs } from '@puniyu/design/vue'

const active = ref('drafts')
const items = [
  { label: '草稿', value: 'drafts' },
  { label: '待审核', value: 'review', disabled: true },
  { label: '已发布', value: 'published' },
]
const drafts = ['春日散步路线', '周末读书笔记']
const published = ['山间旅行日记']
</script>

<template>
  <PTabs v-model="active" :items label="文章状态">
    <template #default="{ item }">
      <ul>
        <li v-for="title in item.value === 'drafts' ? drafts : published" :key="title">{{ title }}</li>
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
