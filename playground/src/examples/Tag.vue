<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '标签', group: '展示', order: 80, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { PTag } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { variants } from '@/components/Playground/definePlayground'

const labels = ['设计', '精选', '审核中', '已发布', '待确认', '失败']

const presets = variants.map((variant, index) => ({
  label: labels[index],
  values: { text: labels[index], variant },
}))
</script>

<template>
  <Playground :component="PTag" :controls="{ variant: variants }" text="设计" :presets preview-presets />
</template>

<example framework="react">
import { PTag } from '@puniyu/design/react'

export default function Example() {
  return <PTag%%attrs%%>{%%text%%}</PTag>
}
</example>

<example framework="nsh">
use puniyu_design::{LabelVariant, tag, styles::color};

tag(%%text%%).variant(LabelVariant::%%variant%%)
</example>

<example framework="flutter">
PTag(%%text%%, variant: PLabelVariant.%%variant%%)
</example>
