<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '气泡卡片', group: '浮层', order: 170 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { PButton, PPopover } from '@puniyu/design/vue'
</script>

<template>
  <PPopover>
    <template #trigger>查看权限</template>
    <template #default="{ close }">
      <p>团队成员可以查看和编辑这篇文章。</p>
      <PButton size="sm" @click="close">知道了</PButton>
    </template>
  </PPopover>
</template>

<example framework="react">
import { PButton, PPopover } from '@puniyu/design/react'

export default function Example() {
  return <PPopover trigger="查看权限">
    {close => <>
      <p>团队成员可以查看和编辑这篇文章。</p>
      <PButton size="sm" onClick={close}>知道了</PButton>
    </>}
  </PPopover>
}
</example>
