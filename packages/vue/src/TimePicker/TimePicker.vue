<script setup lang="ts">
import { useI18n } from '../i18n'
import { useTemplateRef } from 'vue'
import { restoreValue } from '../Input/restoreValue'
import PickerIndicator from '../Input/PickerIndicator.vue'

const { locale } = useI18n()

defineOptions({ inheritAttrs: false })

const { size = 'md' } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
}>()

const model = defineModel<string>({ default: '' })
const restore = restoreValue(model)
const input = useTemplateRef<HTMLInputElement>('input')

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <span class="p-picker-wrap" :data-size="size">
    <input ref="input" :lang="locale" v-bind="$attrs" v-model="model" @input="restore" type="time" class="p-time-picker" :data-size="size" />
    <PickerIndicator type="time" />
  </span>
</template>
