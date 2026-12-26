<script setup lang="ts">
const { direction = 'horizontal', align = 'center', gap = 8, wrap = false } = defineProps<{
  direction?: 'horizontal' | 'vertical'
  align?: 'start' | 'center' | 'end'
  gap?: number
  wrap?: boolean
}>()
</script>

<template>
  <div class="p-space" :data-direction="direction" :data-wrap="wrap" :style="{ gap: Math.max(0, gap) + 'px', alignItems: align }">
    <slot />
  </div>
</template>
