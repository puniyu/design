<script lang="ts">
import type { DemoMeta } from '@/components/Demo/defineDemo'

export const meta = { title: '气泡卡片', group: '浮层', order: 170 } satisfies DemoMeta
</script>

<script setup lang="ts">
import { PButton, PPopover } from '@puniyu/design'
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
