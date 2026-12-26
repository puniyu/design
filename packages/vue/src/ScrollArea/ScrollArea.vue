<script setup lang="ts">
import { useI18n } from '../i18n'
const { t } = useI18n()
const { axis = 'vertical', maxHeight = '240px', label } = defineProps<{
  axis?: 'horizontal' | 'vertical' | 'both'
  maxHeight?: string | number
  label?: string
}>()
</script>

<template>
  <div class="p-scroll-area" role="region" :aria-label="label ?? t('navigation.scrollArea')" tabindex="0" :data-axis="axis"
    :style="{ maxHeight: typeof maxHeight === 'number' ? maxHeight + 'px' : maxHeight }">
    <slot />
  </div>
</template>
