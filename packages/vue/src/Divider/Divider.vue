<script setup lang="ts">
const { orientation = 'horizontal' } = defineProps<{
  orientation?: 'horizontal' | 'vertical'
}>()
</script>

<template>
  <hr class="p-divider" :aria-orientation="orientation">
</template>

<style lang="scss" src="./style.scss"></style>
