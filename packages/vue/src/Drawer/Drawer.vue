<script setup lang="ts">
import PDialog from '../Dialog/Dialog.vue'

const { side = 'right' } = defineProps<{
  title: string
  side?: 'left' | 'right' | 'top' | 'bottom'
}>()
const open = defineModel<boolean>({ required: true })
</script>

<template>
  <PDialog v-model="open" :title class="p-drawer" :data-side="side">
    <div class="p-drawer-body"><slot name="body"><slot /></slot></div>
    <template v-if="$slots.footer" #footer><slot name="footer" /></template>
  </PDialog>
</template>

<style lang="scss" src="./style.scss"></style>
