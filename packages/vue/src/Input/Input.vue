<script setup lang="ts">
import { useTemplateRef } from 'vue'
import { restoreValue } from './restoreValue'

defineOptions({ inheritAttrs: false })

const { type = 'text', size = 'md' } = defineProps<{
  type?: 'text' | 'password' | 'email' | 'search' | 'url' | 'tel'
  size?: 'sm' | 'md' | 'lg'
}>()

const model = defineModel<string>({ default: '' })
const restore = restoreValue(model)
const input = useTemplateRef<HTMLInputElement>('input')

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <span v-if="$slots.prefix || $slots.suffix" class="p-input-group" :data-size="size">
    <span v-if="$slots.prefix" :inert="$attrs.disabled != null && $attrs.disabled !== false"><slot name="prefix" /></span>
    <input ref="input" v-model="model" @input="restore" class="p-input" :type :data-size="size" v-bind="$attrs" />
    <span v-if="$slots.suffix" :inert="$attrs.disabled != null && $attrs.disabled !== false"><slot name="suffix" /></span>
  </span>
  <input v-else ref="input" v-model="model" @input="restore" class="p-input" :type :data-size="size" v-bind="$attrs" />
</template>
