<script setup lang="ts">
const { variant = 'accent' } = defineProps<{
  variant?: 'neutral' | 'accent' | 'info' | 'success' | 'warning' | 'danger'
}>()
</script>

<template>
  <span class="p-badge" :data-variant="variant"><slot /></span>
</template>

<style lang="scss" src="./style.scss"></style>
