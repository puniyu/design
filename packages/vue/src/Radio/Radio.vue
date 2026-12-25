<script setup lang="ts" generic="T extends string | number">
import { useTemplateRef } from 'vue'

defineOptions({ inheritAttrs: false })

const { size = 'md' } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
  value: NoInfer<T>
}>()

const model = defineModel<T>({ required: true })
const input = useTemplateRef<HTMLInputElement>('input')

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <label class="p-radio" :data-size="size">
    <input ref="input" v-bind="$attrs" v-model="model" type="radio" :value />
    <slot />
  </label>
</template>

<style lang="scss" src="./style.scss"></style>
