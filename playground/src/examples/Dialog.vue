<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '对话框', group: '反馈', order: 150 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { ref } from 'vue'
import { PButton, PDialog } from '@puniyu/design/vue'

const open = ref(false)
</script>

<template>
  <PButton @click="open = true">发布文章</PButton>
  <PDialog v-model="open" title="确认发布">
    发布后，所有人都可以阅读这篇文章。
    <template #footer>
      <PButton variant="secondary" autofocus @click="open = false">取消</PButton>
      <PButton @click="open = false">确认发布</PButton>
    </template>
  </PDialog>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PDialog } from '@puniyu/design/react'

export default function Example() {
  const [open, setOpen] = useState(false)
  return <>
    <PButton onClick={() => setOpen(true)}>发布文章</PButton>
    <PDialog open={open} onOpenChange={setOpen} title="确认发布" footer={close => <>
      <PButton variant="secondary" ref={button => { if (button) button.autofocus = true }} onClick={close}>取消</PButton>
      <PButton onClick={close}>确认发布</PButton>
    </>}>
      发布后，所有人都可以阅读这篇文章。
    </PDialog>
  </>
}
</example>
