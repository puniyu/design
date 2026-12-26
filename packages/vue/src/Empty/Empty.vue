<script setup lang="ts">
import { useI18n } from '../i18n'

const { t } = useI18n()
const { message } = defineProps<{ message?: string }>()
</script>

<template>
  <div class="p-empty">
    <div><slot>{{ message ?? t('common.empty') }}</slot></div>
    <div v-if="$slots.action" class="p-empty__action"><slot name="action" /></div>
  </div>
</template>
