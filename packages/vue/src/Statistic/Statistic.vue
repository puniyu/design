<script setup lang="ts">
import { computed } from 'vue'
import { resolveNumberLocale } from '../../../i18n/src'
import { useI18n } from '../i18n'

const { locale: defaultLocale } = useI18n()
const { label, value, locale, precision } = defineProps<{
  label: string
  value: number
  locale?: string
  precision?: number
}>()
const formatted = computed(() => {
  const digits = precision === undefined ? undefined : Math.min(100, Math.max(0, precision || 0))
  return new Intl.NumberFormat(resolveNumberLocale(locale, defaultLocale.value), {
    minimumFractionDigits: digits,
    maximumFractionDigits: digits,
  }).format(value)
})
</script>

<template>
  <dl class="p-statistic">
    <dt>{{ label }}</dt>
    <dd><slot :formatted :value>{{ formatted }}</slot></dd>
  </dl>
</template>
