<script setup lang="ts">
import { computed } from 'vue'

const { value, indeterminate, label } = defineProps<{
  value?: number
  indeterminate?: boolean
  label?: string
}>()
const status = computed(() => label || (indeterminate ? '处理中' : '进度'))
const percent = computed(() => indeterminate ? undefined : Math.min(100, Math.max(0, value || 0)))
</script>

<template>
  <div class="p-progress" role="progressbar" :aria-label="status" :aria-busy="indeterminate || undefined" :aria-valuenow="percent" aria-valuemin="0" aria-valuemax="100">
    <div class="p-progress-track" :data-indeterminate="indeterminate || undefined">
      <div :style="percent === undefined ? undefined : { width: percent + '%' }" />
    </div>
    {{ percent === undefined ? status : percent + '%' }}
  </div>
</template>

<style lang="scss" src="./style.scss"></style>
