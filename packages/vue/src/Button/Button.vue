<script setup lang="ts">
import { computed, type AriaAttributes } from 'vue'

defineOptions({ inheritAttrs: false })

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
    v-bind="$attrs"
    :aria-busy="busy ?? ($attrs['aria-busy'] as AriaAttributes['aria-busy'])"
    :aria-disabled="busy ?? ($attrs['aria-disabled'] as AriaAttributes['aria-disabled'])"
    @click="handleClick"
  >
    <slot />
  </button>
</template>
