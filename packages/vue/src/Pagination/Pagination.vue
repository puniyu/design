<script setup lang="ts">
import { computed, watch } from 'vue'

const { total, pageSize = 10, disabled, label = '分页' } = defineProps<{
  total: number
  pageSize?: number
  disabled?: boolean
  label?: string
}>()
const model = defineModel<number>({ required: true })
const count = computed(() => {
  const size = Number.isFinite(pageSize) ? Math.max(1, Math.floor(pageSize)) : 1
  return Number.isFinite(total) ? Math.max(1, Math.ceil(total / size)) : 1
})
const page = computed(() => Math.min(count.value, Math.max(1, Math.floor(model.value) || 1)))
const pages = computed(() => {
  const start = Math.max(1, Math.min(page.value - 2, count.value - 4))
  return Array.from({ length: Math.min(5, count.value) }, (_, index) => start + index)
})
watch([model, page], () => {
  if (model.value !== page.value) model.value = page.value
}, { immediate: true })
</script>

<template>
  <nav class="p-pagination" :aria-label="label">
    <button type="button" data-size="md" aria-label="上一页" :disabled="disabled || page === 1" @click="model = page - 1"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M15 6l-6 6 6 6" /></svg></button>
    <button
      v-for="number in pages"
      :key="number"
      type="button"
      data-size="md"
      :aria-label="`第 ${number} 页，共 ${count} 页`"
      :aria-current="number === page ? 'page' : undefined"
      :disabled="disabled"
      @click="model = number"
    >{{ number }}</button>
    <button type="button" data-size="md" aria-label="下一页" :disabled="disabled || page === count" @click="model = page + 1"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M9 6l6 6-6 6" /></svg></button>
  </nav>
</template>
