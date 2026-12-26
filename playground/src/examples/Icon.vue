<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '图标', group: '基础', order: 11, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { PIcon } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { sizes } from '@/components/Playground/definePlayground'

const controls = { name: ['check', 'plus', 'arrow', 'external'], size: sizes, label: '' }
const presets = [
  { label: '装饰图标', values: { name: 'check' } },
  { label: '添加', values: { name: 'plus', label: '添加', size: 'sm' } },
  { label: '下一步', values: { name: 'arrow', label: '下一步', size: 'lg' } },
  { label: '外部链接', values: { name: 'external', label: '外部链接' } },
] as const
</script>

<template>
  <Playground :component="PIcon" :controls :presets />
</template>

<example framework="react">
import { PIcon } from '@puniyu/design/react'

export default function Example() {
  return <PIcon%%attrs%% />
}
</example>

<example framework="nsh">
use puniyu_design::{Size, icon, styles::color};

icon(%%nsh:name%%).size(Size::%%size%%).label(%%nsh:label%%)
</example>

<example framework="flutter">
PIcon(name: %%dart:name%%, label: %%dart:label%%, size: PSize.%%size%%)
</example>
