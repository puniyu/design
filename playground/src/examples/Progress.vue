<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'progress.title', group: 'group.feedback', order: 140, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { useDemoDefault } from '@/i18n/demo'
import { demo } from '@/locale'
import { PProgress } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ value: { default: 45, min: 0, max: 100 }, label: demo('progress.uploadProgress') as string })
const resetLabel = useDemoDefault(values, 'label', () => demo('progress.uploadProgress'))
</script>

<template>
  <Playground :component="PProgress" :controls @reset="resetLabel" v-model:values="values" />
</template>

<example framework="react">
import { PProgress } from '@puniyu/design/react'

export default function Example() {
  return <PProgress%%attrs%% />
}
</example>

<example framework="nsh">
use puniyu_design::{progress};

progress(%%nsh:value%% as f32).label(%%nsh:label%%)
</example>

<example framework="flutter">
PProgress(value: %%dart:value%%, label: %%dart:label%%)
</example>
