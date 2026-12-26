<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'icon.title', group: 'group.basics', order: 11, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { useDemoPresets } from '@/i18n/demo'
import { demo } from '@/locale'
import { computed } from 'vue'
import { PIcon } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { sizes } from '@/components/Playground/definePlayground'

const controls = { name: ['check', 'plus', 'arrow', 'external'], size: sizes, label: '' }
const samples = computed(() => [
  { label: demo('icon.decorativeIcon'), values: { name: 'check' } },
  { label: demo('icon.add'), values: { name: 'plus', label: demo('icon.add'), size: 'sm' } },
  { label: demo('icon.next'), values: { name: 'arrow', label: demo('icon.next'), size: 'lg' } },
  { label: demo('icon.externalLink'), values: { name: 'external', label: demo('icon.externalLink') } },
] as const)
const { presets, state, reset } = useDemoPresets(samples, () => ({ name: 'check', size: sizes.default, label: '' }), 'label')
</script>

<template>
  <Playground v-model:values="state" @reset="reset" :component="PIcon" :controls :presets />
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
