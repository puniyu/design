<script setup lang="ts">
const { type = 'info' } = defineProps<{
  type?: 'info' | 'success' | 'warning' | 'danger'
}>()

const icons = {
  info: 'M12 11v6M12 7v.5',
  success: 'M7 12l3 3 7-7',
  warning: 'M12 3 2 21h20ZM12 10v4m0 3v.5',
  danger: 'M9 9l6 6m0-6-6 6',
}
</script>

<template>
  <div class="p-alert" :data-type="type" :role="type === 'danger' ? 'alert' : 'status'">
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
      <circle v-if="type !== 'warning'" cx="12" cy="12" r="10" />
      <path :d="icons[type]" />
    </svg>
    <div><slot /></div>
  </div>
</template>

<style lang="scss" src="./style.scss"></style>
