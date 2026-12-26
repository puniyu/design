<script setup lang="ts">
import PDialog from '../Dialog/Dialog.vue'

const { side = 'right' } = defineProps<{
  title: string
  beforeClose?: () => boolean | void | Promise<boolean | void>
  side?: 'left' | 'right' | 'top' | 'bottom'
}>()
const open = defineModel<boolean>({ required: true })
</script>

<template>
  <PDialog v-model="open" :title :before-close="beforeClose" class="p-drawer" :data-side="side">
    <template #default="{ close }">
      <div class="p-drawer-body"><slot name="body" :close><slot :close /></slot></div>
    </template>
    <template v-if="$slots.footer" #footer="{ close }"><slot name="footer" :close /></template>
  </PDialog>
</template>
