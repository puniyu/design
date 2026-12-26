<script setup lang="ts">
import { computed } from 'vue'
import { useI18n } from '../i18n'

const { t } = useI18n()
const { value, indeterminate, label } = defineProps<{
  value?: number
  indeterminate?: boolean
  label?: string
}>()
const status = computed(() => label || (t(indeterminate ? 'display.processing' : 'display.progress')))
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
