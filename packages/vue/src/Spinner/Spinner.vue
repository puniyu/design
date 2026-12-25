<script setup lang="ts">
const { label = '加载中', size = 'md' } = defineProps<{
  label?: string
  size?: 'sm' | 'md' | 'lg'
}>()
</script>

<template>
  <span class="p-spinner" :data-size="size" role="status">
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <circle cx="12" cy="12" r="9" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-dasharray="42 15" />
    </svg>
    {{ label }}
  </span>
</template>

<style lang="scss" src="./style.scss"></style>
