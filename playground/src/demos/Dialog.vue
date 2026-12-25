<script lang="ts">
import type { DemoMeta } from '@/components/Demo/defineDemo'

export const meta = { title: '对话框', group: '反馈', order: 150 } satisfies DemoMeta
</script>

<script setup lang="ts">
import { ref } from 'vue'
import { PButton, PDialog } from '@puniyu/design'

const open = ref(false)
</script>

<template>
  <PButton @click="open = true">发布文章</PButton>
  <PDialog v-model="open" title="确认发布">
    发布后，所有人都可以阅读这篇文章。
    <template #footer>
      <PButton variant="secondary" autofocus @click="open = false">取消</PButton>
      <PButton @click="open = false">确认发布</PButton>
    </template>
  </PDialog>
</template>
