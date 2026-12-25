<script setup lang="ts">
import { computed } from 'vue'

const {
  variant = 'primary',
  size = 'md',
  type = 'button',
  loading,
  disabled,
} = defineProps<{
  variant?: 'primary' | 'secondary' | 'ghost' | 'danger'
  size?: 'sm' | 'md' | 'lg'
  type?: 'button' | 'submit' | 'reset'
  disabled?: boolean
  loading?: boolean
}>()

const busy = computed(() => (loading && !disabled) || undefined)
const emit = defineEmits<{ click: [event: MouseEvent] }>()

function handleClick(event: MouseEvent) {
  if (disabled || loading) {
    event.preventDefault()
    event.stopImmediatePropagation()
    return
  }
  emit('click', event)
}
</script>

<template>
  <button
    class="p-button"
    :data-variant="variant"
    :data-size="size"
    :type
    :disabled
    :aria-busy="busy"
    :aria-disabled="busy"
    @click="handleClick"
  >
    <slot />
  </button>
</template>

<style lang="scss" src="./style.scss"></style>
