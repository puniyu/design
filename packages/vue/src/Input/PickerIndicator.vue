<script setup lang="ts">
defineProps<{ type: 'date' | 'time' }>()

function open(event: MouseEvent) {
  const input = (event.currentTarget as HTMLElement).previousElementSibling as HTMLInputElement
  if (input.disabled || input.readOnly) return
  input.focus()
  try {
    if (input.showPicker) input.showPicker()
    else input.click()
  } catch {
    input.click()
  }
}
</script>

<template>
  <span aria-hidden="true" @mousedown.prevent @click.prevent="open">
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
      <template v-if="type === 'date'"><rect x="3" y="5" width="18" height="16" rx="2" /><path d="M7 3v4m10-4v4M3 10h18" /></template>
      <template v-else><circle cx="12" cy="12" r="9" /><path d="M12 7v5l3 2" /></template>
    </svg>
  </span>
</template>
