<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '徽标', group: '展示', order: 90, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { PBadge } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { variants } from '@/components/Playground/definePlayground'

const labels = ['3', '12', '99+', '完成', '待办', '8']

const presets = variants.map((variant, index) => ({
  label: labels[index],
  values: { text: labels[index], variant },
}))
</script>

<template>
  <Playground :component="PBadge" :controls="{ variant: { options: variants, default: 'accent' } }" text="12" :presets preview-presets />
</template>

<example framework="react">
import { PBadge } from '@puniyu/design/react'

export default function Example() {
  return <PBadge%%attrs%%>{%%text%%}</PBadge>
}
</example>

<example framework="nsh">
use puniyu_design::{LabelVariant, badge, styles::color};

badge(%%text%%).variant(LabelVariant::%%variant%%)
</example>

<example framework="flutter">
PBadge(%%text%%, variant: PLabelVariant.%%variant%%)
</example>
