<script lang="ts">
import type { DemoMeta } from '@/components/Demo/defineDemo'

export const meta = { title: '下拉菜单', group: '浮层', order: 180 } satisfies DemoMeta
</script>

<script setup lang="ts">
import { ref } from 'vue'
import { PDropdown } from '@puniyu/design'

const items = [
  { label: '复制', value: 'copy' },
  { label: '移动', value: 'move', disabled: true },
  { label: '归档', value: 'archive' },
]
const selected = ref('')
</script>

<template>
  <PDropdown :items @select="selected = $event">更多操作</PDropdown>
  <span role="status">{{ items.find(item => item.value === selected)?.label }}</span>
</template>
