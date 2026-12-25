<script setup lang="ts">
const { lines = 1, circle = false, radius = '6px' } = defineProps<{
  lines?: number
  circle?: boolean
  radius?: string
}>()
</script>

<template>
  <div class="p-skeleton" aria-hidden="true" :data-circle="circle" :style="{ borderRadius: circle ? '50%' : radius }">
    <span v-for="line in circle ? 1 : lines" :key="line" />
  </div>
</template>

<style lang="scss" src="./style.scss"></style>
