<script lang="ts">
import type { DemoMeta } from '@/components/Demo/defineDemo'

export const meta = { title: '抽屉', group: '反馈', order: 151 } satisfies DemoMeta
</script>

<script setup lang="ts">
import { ref } from 'vue'
import { PDrawer, PButton } from '@puniyu/design'

const open = ref(false)
const sides = { left: '左侧', right: '右侧', top: '顶部', bottom: '底部' }
const side = ref<keyof typeof sides>('right')
</script>

<template>
  <PButton v-for="(label, direction) in sides" :key="direction" variant="secondary"
    @click="side = direction; open = true">{{ label }}</PButton>
  <PDrawer v-model="open" title="文章详情" :side>
    <template #body>这篇文章已保存为草稿，仅自己可见。</template>
    <template #footer>
      <PButton autofocus @click="open = false">知道了</PButton>
    </template>
  </PDrawer>
</template>
