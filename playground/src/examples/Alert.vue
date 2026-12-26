<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'alert.title', group: 'group.feedback', order: 120, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { PAlert } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const messages = {
  info: 'alert.autosaveTip',
  success: 'alert.draftSaved',
  warning: 'alert.storageWarning',
  danger: 'alert.saveError',
}
</script>

<template>
  <Playground :component="PAlert" :controls="{ type: Object.keys(messages) }" :content="({ type }) => demo(messages[type as keyof typeof messages])" />
</template>

<example framework="react">
import { PAlert } from '@puniyu/design/react'

export default function Example() {
  return <PAlert%%attrs%%>{%%text%%}</PAlert>
}
</example>

<example framework="nsh">
use puniyu_design::{FeedbackStatus, alert};

alert(%%nshText%%).status(FeedbackStatus::%%case:type%%)
</example>

<example framework="flutter">
PAlert(type: PFeedbackStatus.%%enum:type%%, child: Text(%%text%%))
</example>
