<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '排版', group: '展示', order: 10, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { PTypography } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const variant = ['body', 'reading', 'display', 'h1', 'h2', 'h3', 'h4'] as const
const labels = ['应用正文', '阅读正文', '展示标题', '大标题', '页面标题', '分区标题', '组件标题']
const presets = variant.map((variant, index) => ({
  label: labels[index],
  values: { variant, text: variant === 'reading' ? '沿着河岸慢慢走，路边的樱花从初春一路开到四月。' : labels[index] },
}))
</script>

<template>
  <Playground :component="PTypography" :controls="{ variant }" text="应用正文" :presets />
</template>

<example framework="react">
import { PTypography } from '@puniyu/design/react'

export default function Example() {
  return <PTypography%%attrs%%>{%%text%%}</PTypography>
}
</example>

<example framework="nsh">
use puniyu_design::{TypographyVariant, typography, styles::color};

typography(%%text%%).variant(TypographyVariant::%%variant%%)
</example>

<example framework="flutter">
PTypography(%%text%%, variant: PTypographyVariant.%%variant%%)
</example>
