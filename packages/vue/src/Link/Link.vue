<script setup lang="ts">
const { href, external = false, disabled = false } = defineProps<{
  href: string
  external?: boolean
  disabled?: boolean
}>()
const emit = defineEmits<{ click: [event: MouseEvent] }>()

function activate(event: MouseEvent) {
  if (disabled) event.preventDefault()
  else emit('click', event)
}
</script>

<template>
  <a class="p-link" :href="disabled ? undefined : href" :role="disabled ? 'link' : undefined"
    :aria-disabled="disabled || undefined" :tabindex="disabled ? -1 : undefined"
    :target="external ? '_blank' : undefined" :rel="external ? 'noopener noreferrer' : undefined" @click="activate">
    <slot />
  </a>
</template>
