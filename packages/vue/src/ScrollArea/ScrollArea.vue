<script setup lang="ts">
const { axis = 'vertical', maxHeight = '240px', label = '滚动区域' } = defineProps<{
  axis?: 'horizontal' | 'vertical' | 'both'
  maxHeight?: string | number
  label?: string
}>()
</script>

<template>
  <div class="p-scroll-area" role="region" :aria-label="label" tabindex="0" :data-axis="axis"
    :style="{ maxHeight: typeof maxHeight === 'number' ? maxHeight + 'px' : maxHeight }">
    <slot />
  </div>
</template>
