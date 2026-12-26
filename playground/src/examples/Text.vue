<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '文本', group: '展示', order: 20, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { useDemoPresets } from '@/i18n/demo'
import { demo } from '@/locale'
import { computed } from 'vue'
import { PText } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const variant = ['body', 'compact', 'control', 'caption', 'code'] as const
const labels = ['应用正文', '紧凑数据', '控件标签', '注释', '代码']
const samples = computed(() => {
  const items = variant.map((variant, index) => ({
    label: demo(labels[index]),
    values: { variant, text: variant === 'code' ? 'pnpm add @puniyu/design' : demo(labels[index]), copyable: variant === 'code', lines: 0 },
  }))
  const longText = demo('沿着河岸慢慢走，路边的樱花从初春一路开到四月。穿过石桥，沿着树荫下的小径向前，就能看到湖边的长椅。清晨的湖面映着天空，几只水鸟在芦苇间穿行。').repeat(3)
  for (const lines of [1, 2]) {
    items.push({ label: lines === 1 ? demo('单行省略') : demo('两行省略'), values: { variant: 'body', text: longText, lines, copyable: true } })
  }
  return items
})
const { presets, state, reset } = useDemoPresets(samples, () => ({ variant: 'body', lines: 0, copyable: false, text: demo('应用正文') }))
</script>

<template>
  <Playground v-model:values="state" @reset="reset" :component="PText" :controls="{ variant, lines: [0, 1, 2, 3], copyable: false }" :text="demo('应用正文')" :presets />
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
