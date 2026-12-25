<script setup lang="ts">
const { message = '暂无数据' } = defineProps<{ message?: string }>()
</script>

<template>
  <div class="p-empty">
    <div><slot>{{ message }}</slot></div>
    <div v-if="$slots.action" class="p-empty__action"><slot name="action" /></div>
  </div>
</template>

<style lang="scss" src="./style.scss"></style>
