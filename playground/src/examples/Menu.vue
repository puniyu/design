<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '导航菜单', group: '导航', order: 193 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { ref } from 'vue'
import { PMenu } from '@puniyu/design/vue'

const page = ref('草稿')
const items = [
  { label: '概览', value: '概览' },
  { label: '文章', value: '文章', children: [
    { label: '草稿', value: '草稿' },
    { label: '已发布', value: '已发布' },
  ] },
  { label: '团队设置', value: '团队设置', disabled: true },
]
</script>

<template>
  <PMenu v-model="page" :items label="工作区" />
  <span aria-live="polite">当前页面为{{ page }}</span>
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
