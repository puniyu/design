<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '提示', group: '反馈', order: 120, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { PAlert } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const messages = {
  info: '提示：草稿每分钟自动保存一次。',
  success: '草稿已保存。',
  warning: '存储空间即将用完，请清理旧草稿。',
  danger: '保存失败，请检查网络后重试。',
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
