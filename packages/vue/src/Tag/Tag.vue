<script setup lang="ts">
const { variant = 'neutral' } = defineProps<{
  variant?: 'neutral' | 'accent' | 'info' | 'success' | 'warning' | 'danger'
}>()
</script>

<template>
  <span class="p-tag" :data-variant="variant"><slot /></span>
</template>

<style lang="scss" src="./style.scss"></style>
