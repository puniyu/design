<script lang="ts">
import type { DemoMeta } from '@/components/Demo/defineDemo'

export const meta = { title: '骨架屏', group: '反馈', order: 153 } satisfies DemoMeta
</script>

<script setup lang="ts">
import { ref } from 'vue'
import { PSkeleton, PButton } from '@puniyu/design'

const loading = ref(true)
</script>

<template>
  <div style="display: grid; gap: 16px; width: min(100%, 320px)">
    <div :aria-busy="loading">
      <div v-if="loading" style="display: flex; align-items: center; gap: 12px">
        <PSkeleton circle />
        <PSkeleton :lines="3" radius="4px" />
      </div>
      <div v-else>小林 · 今天分享了《春日散步路线》</div>
    </div>
    <span role="status">{{ loading ? '正在加载动态…' : '动态已加载' }}</span>
    <PButton @click="loading = !loading">{{ loading ? '完成加载' : '重新加载' }}</PButton>
  </div>
</template>
