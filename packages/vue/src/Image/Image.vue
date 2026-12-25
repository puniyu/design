<script setup lang="ts">
import { ref, watch } from 'vue'
import PDialog from '../Dialog/Dialog.vue'

const { src, alt, preview = false } = defineProps<{
  src: string
  alt: string
  preview?: boolean
}>()
const open = ref(false)
const failed = ref(false)
watch(() => src, () => { failed.value = false })
watch([() => src, () => preview, failed], () => { open.value = false })
</script>

<template>
  <span class="p-image">
    <span v-if="!src || failed" role="status"><slot name="fallback">{{ alt }} 图片加载失败</slot></span>
    <button v-else-if="preview" type="button" aria-haspopup="dialog" :aria-label="`预览图片 ${alt}`" @click="open = true">
      <img :key="src" :src :alt @error="failed = true">
    </button>
    <img v-else :key="src" :src :alt @error="failed = true">
    <PDialog v-if="preview" v-model="open" class="p-image__dialog" :title="alt || '图片预览'">
      <img v-if="open" :src :alt @error="failed = true">
    </PDialog>
  </span>
</template>
