<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'badge.title', group: 'group.display', order: 90, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { useDemoPresets } from '@/i18n/demo'
import { demo } from '@/locale'
import { computed } from 'vue'
import { PBadge } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { variants } from '@/components/Playground/definePlayground'

const labels = ['3', '12', '99+', 'badge.done', 'badge.toDo', '8']

const samples = computed(() => variants.map((variant, index) => ({
  label: demo(labels[index]),
  values: { text: demo(labels[index]), variant },
})))
const { presets, state, reset } = useDemoPresets(samples, () => ({ variant: 'accent', text: '12' }))
</script>

<template>
  <Playground v-model:values="state" @reset="reset" :component="PBadge" :controls="{ variant: { options: variants, default: 'accent' } }" text="12" :presets preview-presets />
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
