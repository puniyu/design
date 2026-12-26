<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '加载中', group: '反馈', order: 130, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { PSpinner } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ label: ['正在加载文章', '正在保存草稿', '正在上传图片'] })
</script>

<template>
  <Playground :component="PSpinner" :controls v-model:values="values" />
</template>

<example framework="react">
import { PSpinner } from '@puniyu/design/react'

export default function Example() {
  return <PSpinner%%attrs%% />
}
</example>

<example framework="nsh">
use puniyu_design::{spinner};

spinner().label(%%nsh:label%%)
</example>

<example framework="flutter">
PSpinner(label: %%dart:label%%)
</example>
