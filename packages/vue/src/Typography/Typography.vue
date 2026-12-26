<script setup lang="ts">
const { variant = 'body' } = defineProps<{ variant?: 'body' | 'reading' | 'display' | 'h1' | 'h2' | 'h3' | 'h4' }>()
</script>

<template>
  <component :is="variant === 'display' ? 'h1' : variant.startsWith('h') ? variant : 'p'" class="p-typography" :data-variant="variant"><slot /></component>
</template>
