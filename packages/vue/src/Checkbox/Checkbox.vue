<script setup lang="ts" generic="T extends boolean | (string | number)[]">
import { useTemplateRef } from 'vue'

defineOptions({ inheritAttrs: false })

const { size = 'md' } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
  indeterminate?: boolean
}>()

const model = defineModel<T>({ required: true })
const input = useTemplateRef<HTMLInputElement>('input')

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <label class="p-checkbox" :data-size="size">
    <input ref="input" v-bind="$attrs" v-model="model" type="checkbox" :indeterminate />
    <slot />
  </label>
</template>

<style lang="scss" src="./style.scss"></style>
