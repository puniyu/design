<script setup lang="ts">
import { useI18n } from '../i18n'

const { t } = useI18n()
const { label, size = 'md' } = defineProps<{
  label?: string
  size?: 'sm' | 'md' | 'lg'
}>()
</script>

<template>
  <span class="p-spinner" :data-size="size" role="status">
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <circle cx="12" cy="12" r="9" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-dasharray="42 15" />
    </svg>
    {{ label ?? t('common.loading') }}
  </span>
</template>
