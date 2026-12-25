<script setup lang="ts">
import { ref, watch } from 'vue'

const { src, alt = '', size = 'md', text } = defineProps<{
  src?: string
  alt?: string
  size?: 'sm' | 'md' | 'lg' | number
  text?: string
}>()
const failed = ref(false)
watch(() => src, () => { failed.value = false })
</script>

<template>
  <span class="p-avatar" :style="{ width: typeof size === 'number' ? size + 'px' : 'var(--p-size-' + size + ')' }">
    <img v-if="src && !failed" :key="src" :src :alt @error="failed = true">
    <span v-else :role="alt ? 'img' : undefined" :aria-label="alt || undefined">
      <slot>{{ text ?? Array.from(alt)[0] }}</slot>
    </span>
  </span>
</template>
