<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'tooltip.title', group: 'group.overlays', order: 160, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { PTooltip } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
</script>

<template>
  <Playground :component="PTooltip" :props="{ content: demo('tooltip.visibilityHint') }" :content="demo('tooltip.saveDraft')" />
</template>

<example framework="react">
import { PTooltip } from '@puniyu/design/react'

export default function Example() {
  return <PTooltip%%attrs%%>{%%text%%}</PTooltip>
}
</example>

<example framework="flutter">
PTooltip(content: %%dart:content%%, child: Text(%%text%%))
</example>

<example framework="nsh">
use puniyu_design::{tooltip};

tooltip(%%nshText%%, %%nsh:content%%)
</example>
