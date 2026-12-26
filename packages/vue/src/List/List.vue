<script setup lang="ts" generic="T extends { label: string }">
import { useI18n } from '../i18n'

const { t } = useI18n()
defineProps<{ items: readonly T[] }>()
</script>

<template>
  <ul v-if="items.length" class="p-list">
    <li v-for="(item, index) in items" :key="index">
      <slot :item :index>{{ item.label }}</slot>
    </li>
  </ul>
  <p v-else class="p-list p-list--empty"><slot name="empty">{{ t('common.empty') }}</slot></p>
</template>
