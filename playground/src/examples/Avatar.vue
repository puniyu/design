<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '头像', group: '展示', order: 115 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { PAvatar } from '@puniyu/design/vue'

const image = 'data:image/svg+xml,' + encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40"><rect width="40" height="40" fill="#f2a7c3"/><circle cx="20" cy="15" r="8" fill="white"/><circle cx="20" cy="40" r="15" fill="white"/></svg>',
)
</script>

<template>
  <PAvatar size="sm" text="林" alt="林遥" />
  <PAvatar :src="image" alt="个人头像" />
  <PAvatar size="lg" alt="夏宁">XN</PAvatar>
</template>

<example framework="react">
import { PAvatar } from '@puniyu/design/react'

const image = 'data:image/svg+xml,' + encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40"><rect width="40" height="40" fill="#f2a7c3"/><circle cx="20" cy="15" r="8" fill="white"/><circle cx="20" cy="40" r="15" fill="white"/></svg>',
)

export default function Example() {
  return <>
    <PAvatar size="sm" text="林" alt="林遥" />
    <PAvatar src={image} alt="个人头像" />
    <PAvatar size="lg" alt="夏宁">XN</PAvatar>
  </>
}
</example>
