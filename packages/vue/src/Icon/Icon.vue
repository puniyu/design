<script setup lang="ts">
const paths = {
  check: 'M4 12L10 18L20 6',
  plus: 'M4 12H20M12 4V20',
  arrow: 'M4 12H20M13 5L20 12L13 19',
  external: 'M9 5H4V20H19V15M10 14L20 4M12 4H20V12',
}
const { name = 'check', size = 'md', label } = defineProps<{
  name?: keyof typeof paths
  size?: 'sm' | 'md' | 'lg'
  label?: string
}>()
</script>

<template>
  <svg class="p-icon" :data-size="size" viewBox="0 0 24 24" focusable="false"
    :role="label?.trim() ? 'img' : undefined" :aria-label="label?.trim() || undefined" :aria-hidden="label?.trim() ? undefined : true">
    <slot><path :d="paths[name]" /></slot>
  </svg>
</template>
