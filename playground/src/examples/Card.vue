<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '卡片', group: '展示', order: 100, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PCard } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { escapeMarkup } from '@/components/Playground/definePlayground'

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

const tokens = computed(() => ({
  header: state.value.header ? ' header="项目周报"' : '',
  footer: state.value.footer ? ' footer="更新于今天 10:30"' : '',
  flutterHeader: state.value.header ? "const Text('项目周报')" : 'null',
  flutterFooter: state.value.footer ? "const Text('更新于今天 10:30')" : 'null',
  body: JSON.stringify(body.value),
}))
</script>

<template>
  <Playground :tokens="tokens" :content="body"
    v-model:values="state" :controls :presets :example>
    <template #default>
      <PCard>
        <template v-if="state.header" #header>项目周报</template>
        {{ body }}
        <template v-if="state.footer" #footer>更新于今天 10:30</template>
      </PCard>
    </template>
  </Playground>
</template>

<example framework="react">
import { PCard } from '@puniyu/design/react'

export default function Example() {
  return <PCard%%header%%%%footer%%>{%%body%%}</PCard>
}
</example>

<example framework="nsh">
use puniyu_design::{card};

{
    let mut report = card(text(%%nshText%%));
    if %%nsh:header%% {
        report = report.header(text("项目周报"));
    }
    if %%nsh:footer%% {
        report = report.footer(text("更新于今天 10:30"));
    }
    report
}
</example>

<example framework="flutter">
PCard(
  header: %%flutterHeader%%,
  footer: %%flutterFooter%%,
  child: Text(%%dart:body%%),
)
</example>
