<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '文字提示', group: '浮层', order: 160, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { PTooltip } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
</script>

<template>
  <Playground :component="PTooltip" :props="{ content: demo('草稿仅自己可见。发布后所有人可读。按 Esc 关闭提示。') }" :content="demo('保存草稿')" />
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
