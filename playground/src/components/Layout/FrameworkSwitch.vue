<script setup lang="ts">
import { t } from '@/locale'

defineProps<{ frameworks: string[] }>()
const framework = defineModel<string>('framework', { required: true })
</script>

<template>
  <div class="framework" role="group" :aria-label="t('示例框架', 'Example framework', '範例框架', 'フレームワーク')">
    <button v-for="name in frameworks" :key="name" class="tool" type="button" :aria-pressed="framework === name" @click="framework = name">
      {{ name === 'nsh' ? 'NSH' : name.charAt(0).toUpperCase() + name.slice(1) }}
    </button>
  </div>
</template>

<style scoped>
.framework {
  display: grid;
  grid-auto-flow: column;
  grid-auto-columns: 1fr;
  padding: 3px;
  background: var(--muted);
  border-radius: 12px;
}
.tool { min-height: var(--p-size-touch); padding-inline: 4px; }
</style>
