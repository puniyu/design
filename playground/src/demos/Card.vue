<script lang="ts">
import type { DemoMeta } from '@/components/Demo/defineDemo'

export const meta = { title: '卡片', group: '展示', order: 100, custom: true } satisfies DemoMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PCard } from '@puniyu/design'
import DemoPanel from '@/components/Demo/index.vue'
import { escapeMarkup } from '@/components/Demo/codegen'

const controls = { 正文: '本周已完成 6 个页面的设计评审。', header: true, footer: true }
const presets = [
  { label: '完整卡片', values: {} },
  { label: '仅标题和正文', values: { footer: false } },
  { label: '仅正文', values: { header: false, footer: false } },
] as const
const state = ref({ ...controls })
const body = computed(() => state.value.正文.trim() || controls.正文)
const example = computed(() => [
  '<PCard>',
  state.value.header && '  <template #header>项目周报</template>',
  '  ' + escapeMarkup(body.value),
  state.value.footer && '  <template #footer>更新于今天 10:30</template>',
  '</PCard>',
].filter(Boolean).join('\n'))
</script>

<template>
  <DemoPanel v-model:values="state" :controls :presets :example>
    <template #default>
      <PCard>
        <template v-if="state.header" #header>项目周报</template>
        {{ body }}
        <template v-if="state.footer" #footer>更新于今天 10:30</template>
      </PCard>
    </template>
  </DemoPanel>
</template>
