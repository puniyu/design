<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'text.title', group: 'group.display', order: 20, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { useDemoPresets } from '@/i18n/demo'
import { demo, locale } from '@/locale'
import { computed } from 'vue'
import { PText } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const variant = ['body', 'compact', 'control', 'caption', 'code'] as const
const labels = ['text.bodyText', 'text.compactData', 'text.controlLabel', 'text.note', 'text.code']
const samples = computed(() => {
  const items = variant.map((variant, index) => ({
    label: demo(labels[index]),
    values: { variant, text: variant === 'code' ? 'git clone https://github.com/puniyu/design.git' : demo(labels[index]), copyable: variant === 'code', lines: 0 },
  }))
  const longText = Array(3).fill(demo('text.readingSample')).join(locale.value === 'en-US' ? ' ' : '')
  for (const lines of [1, 2]) {
    items.push({ label: lines === 1 ? demo('text.oneLineEllipsis') : demo('text.twoLineEllipsis'), values: { variant: 'body', text: longText, lines, copyable: true } })
  }
  return items
})
const { presets, state, reset } = useDemoPresets(samples, () => ({ variant: 'body', lines: 0, copyable: false, text: demo('text.bodyText') }))
</script>

<template>
  <Playground v-model:values="state" @reset="reset" :component="PText" :controls="{ variant, lines: [0, 1, 2, 3], copyable: false }" :text="demo('text.bodyText')" :presets />
</template>

<example framework="react">
import { PText } from '@puniyu/design/react'

export default function Example() {
  return <PText%%attrs%%>{%%text%%}</PText>
}
</example>

<example framework="nsh">
use puniyu_design::{TextVariant, p_text, styles::color};

p_text(%%text%%).variant(TextVariant::%%variant%%).lines(%%nsh:lines%%).copyable(%%nsh:copyable%%)
</example>

<example framework="flutter">
PText(%%text%%, variant: PTextVariant.%%variant%%, lines: %%dart:lines%%, copyable: %%dart:copyable%%)
</example>
