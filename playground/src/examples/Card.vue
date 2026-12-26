<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'card.title', group: 'group.display', order: 100, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { useDemoPresets } from '@/i18n/demo'
import { demo } from '@/locale'
import { computed } from 'vue'
import { PCard } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { dartString } from '@/components/Playground/flutter'
import { escapeMarkup } from '@/components/Playground/definePlayground'

const controls = { get 'card.body'() { return demo('card.reviewSummary') }, header: true, footer: true }
const samples = computed(() => [
  { get label() { return demo('card.fullCard') }, values: {} },
  { get label() { return demo('card.titleAndBody') }, values: { footer: false } },
  { get label() { return demo('card.bodyOnly') }, values: { header: false, footer: false } },
] as const)
const { presets, state, reset } = useDemoPresets(samples, () => ({ ...controls }), 'card.body')
const body = computed(() => String(state.value['card.body']).trim() || controls['card.body'])
const example = computed(() => [
  '<PCard>',
  state.value.header && `  <template #header>${escapeMarkup(demo('card.weeklyProjectReport'))}</template>`,
  '  ' + escapeMarkup(body.value),
  state.value.footer && `  <template #footer>${escapeMarkup(demo('card.updatedAt'))}</template>`,
  '</PCard>',
].filter(Boolean).join('\n'))

const tokens = computed(() => ({
  header: state.value.header ? ` header={${JSON.stringify(demo('card.weeklyProjectReport'))}}` : '',
  footer: state.value.footer ? ` footer={${JSON.stringify(demo('card.updatedAt'))}}` : '',
  flutterHeader: state.value.header ? `const Text(${dartString(demo('card.weeklyProjectReport'))})` : 'null',
  flutterFooter: state.value.footer ? `const Text(${dartString(demo('card.updatedAt'))})` : 'null',
  body: JSON.stringify(body.value),
}))
</script>

<template>
  <Playground :tokens="tokens" :content="body"
    v-model:values="state" :controls :presets :example @reset="reset">
    <template #default>
      <PCard>
        <template v-if="state.header" #header>{{ demo('card.weeklyProjectReport') }}</template>
        {{ body }}
        <template v-if="state.footer" #footer>{{ demo('card.updatedAt') }}</template>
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
        report = report.header(text("%%rust:card.weeklyProjectReport%%"));
    }
    if %%nsh:footer%% {
        report = report.footer(text("%%rust:card.updatedTodayAt%% 10:30"));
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
