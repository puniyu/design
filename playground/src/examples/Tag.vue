<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'tag.title', group: 'group.display', order: 80, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { useDemoPresets } from '@/i18n/demo'
import { demo } from '@/locale'
import { computed } from 'vue'
import { PTag } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { variants } from '@/components/Playground/definePlayground'

const labels = ['tag.design', 'tag.featured', 'tag.inReview', 'tag.published', 'tag.pending', 'tag.failed']

const samples = computed(() => variants.map((variant, index) => ({
  label: demo(labels[index]),
  values: { text: demo(labels[index]), variant },
})))
const { presets, state, reset } = useDemoPresets(samples, () => ({ variant: variants[0], text: demo('tag.design') }))
</script>

<template>
  <Playground v-model:values="state" @reset="reset" :component="PTag" :controls="{ variant: variants }" :text="demo('tag.design')" :presets preview-presets />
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
