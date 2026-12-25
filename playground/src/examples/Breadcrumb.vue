<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '面包屑', group: '导航', order: 192 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { ref } from 'vue'
import { PBreadcrumb, PButton } from '@puniyu/design/vue'

const path = [{ label: '工作区' }, { label: '文章' }, { label: '春日随笔' }]
const depth = ref(path.length)
</script>

<template>
  <PBreadcrumb :items="path.slice(0, depth)">
    <template #default="{ item, index }">
      <button type="button" @click="depth = index + 1">{{ item.label }}</button>
    </template>
  </PBreadcrumb>
  <PButton v-if="depth < path.length" variant="secondary" @click="depth++">
    打开{{ path[depth]?.label }}
  </PButton>
</template>

<example framework="react">
import { useState } from 'react'
import { PBreadcrumb, PButton } from '@puniyu/design/react'

export default function Example() {
  const path = [{ label: '工作区' }, { label: '文章' }, { label: '春日随笔' }]
  const [depth, setDepth] = useState(path.length)
  return (
    <>
      <PBreadcrumb items={path.slice(0, depth)} renderItem={(item, index) => (
        <button type="button" onClick={() => setDepth(index + 1)}>{item.label}</button>
      )} />
      {depth < path.length && <PButton variant="secondary" onClick={() => setDepth(depth + 1)}>打开{path[depth]?.label}</PButton>}
    </>
  )
}
</example>
