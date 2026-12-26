<script setup lang="ts">
import { useI18n } from '../i18n'
import { useTemplateRef } from 'vue'
import { restoreValue } from '../Input/restoreValue'

const { locale } = useI18n()

defineOptions({ inheritAttrs: false })

const { size = 'md' } = defineProps<{
  size?: 'sm' | 'md' | 'lg'
}>()

const model = defineModel<string>({ default: '#000000' })
const restore = restoreValue(model)
const input = useTemplateRef<HTMLInputElement>('input')

defineExpose({ focus: () => input.value?.focus() })
</script>

<template>
  <label class="p-color-picker-wrap" :data-size="size">
    <input ref="input" :lang="locale" v-bind="$attrs" v-model="model" @input="restore" type="color" class="p-color-picker" :data-size="size" />
    <span aria-hidden="true"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m6 9 6 6 6-6" /></svg></span>
  </label>
</template>
