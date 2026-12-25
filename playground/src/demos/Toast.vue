<script lang="ts">
import type { DemoMeta } from '@/components/Demo/defineDemo'

export const meta = { title: '轻提示', group: '反馈', order: 152 } satisfies DemoMeta
</script>

<script setup lang="ts">
import { ref } from 'vue'
import { PToast, PButton, PDialog, toast } from '@puniyu/design'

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
