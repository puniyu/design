<script setup lang="ts">
import { useTemplateRef } from 'vue'

defineOptions({ inheritAttrs: false })

const { size = 'md' } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
}>()

const model = defineModel<boolean>({ required: true })
const input = useTemplateRef<HTMLInputElement>('input')

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <label class="p-switch" :data-size="size">
    <input ref="input" v-bind="$attrs" v-model="model" type="checkbox" role="switch" />
    <slot />
  </label>
</template>

<style lang="scss" src="./style.scss"></style>
