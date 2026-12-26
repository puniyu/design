<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'typography.title', group: 'group.display', order: 10, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { useDemoPresets } from '@/i18n/demo'
import { demo } from '@/locale'
import { computed } from 'vue'
import { PTypography } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const variant = ['body', 'reading', 'display', 'h1', 'h2', 'h3', 'h4'] as const
const labels = ['typography.bodyText', 'typography.readingText', 'typography.displayHeading', 'typography.largeHeading', 'typography.pageHeading', 'typography.sectionHeading', 'typography.componentHeading']
const samples = computed(() => variant.map((variant, index) => ({
  label: demo(labels[index]),
  values: { variant, text: variant === 'reading' ? demo('typography.readingSample') : demo(labels[index]) },
})))
const { presets, state, reset } = useDemoPresets(samples, () => ({ variant: 'body', text: demo('typography.bodyText') }))
</script>

<template>
  <Playground v-model:values="state" @reset="reset" :component="PTypography" :controls="{ variant }" :text="demo('typography.bodyText')" :presets />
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
