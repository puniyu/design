<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '轻提示', group: '反馈', order: 152 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { ref } from 'vue'
import { PToast, PButton, PDialog, toast } from '@puniyu/design/vue'

const open = ref(false)
function save() {
  toast('草稿已保存', { type: 'success', duration: 3000 })
}
</script>

<template>
  <PToast />
  <PButton @click="save">保存草稿</PButton>
  <PButton variant="secondary" @click="open = true">编辑文章</PButton>
  <PDialog v-model="open" title="编辑文章">
    保存后可以继续编辑。
    <template #footer>
      <PButton variant="secondary" @click="open = false">关闭</PButton>
      <PButton autofocus @click="save">保存草稿</PButton>
    </template>
  </PDialog>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PDialog, PToast, toast } from '@puniyu/design/react'

export default function Example() {
  const [open, setOpen] = useState(false)
  function save() {
    toast('草稿已保存', { type: 'success', duration: 3000 })
  }
  return <>
    <PToast />
    <PButton onClick={save}>保存草稿</PButton>
    <PButton variant="secondary" onClick={() => setOpen(true)}>编辑文章</PButton>
    <PDialog open={open} onOpenChange={setOpen} title="编辑文章" footer={close => <>
      <PButton variant="secondary" onClick={close}>关闭</PButton>
      <PButton autoFocus onClick={save}>保存草稿</PButton>
    </>}>
      保存后可以继续编辑。
    </PDialog>
  </>
}
</example>
