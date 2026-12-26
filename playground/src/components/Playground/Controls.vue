<script setup lang="ts">
import { computed, inject, type WritableComputedRef } from 'vue'
import { demo, t } from '@/locale'
import { componentNameKey, type Values } from './definePlayground'
import { describe } from './api/describe'

type Field = {
  key: string
  value: Values[string]
  model: WritableComputedRef<Values[string]>
  options?: readonly (string | number)[]
  range?: { min: number, max: number }
}

const { fields } = defineProps<{
  fields: Field[]
  text?: string
  textLabel: string
  reset?: () => void
}>()
const component = inject(componentNameKey)!
function description(key: string) {
  return describe(key, 'props', component.value)
}
const slotText = defineModel<Values[string]>({ required: true })
const flags = computed(() => fields.filter(field => typeof field.value === 'boolean'))
const inputs = computed(() => fields.filter(field => typeof field.value !== 'boolean'))
</script>

<template>
  <section class="controls" :aria-label="t('properties')">
    <div class="row">
      <h2>{{ t('properties') }}</h2>
      <button v-if="reset" class="tool" type="button" @click="reset()">
        <svg viewBox="0 0 24 24" aria-hidden="true">
          <path d="M3 4v6h6M4 10a8 8 0 1 1 1 7" />
        </svg>
        {{ t('reset') }}
      </button>
    </div>
    <slot />
    <label v-if="text !== undefined">{{ textLabel }}<input v-model="slotText" type="text" :placeholder="text"></label>
    <label v-for="field in inputs" :key="field.key" :title="description(field.key)">{{ demo(field.key) }}
      <select v-if="field.options" v-model="field.model.value">
        <option v-for="option in field.options" :key="option" :value="option">{{ demo(String(option)) }}</option>
      </select>
      <template v-else-if="field.range">
        · {{ field.model.value }}
        <input v-model.number="field.model.value" type="range" :min="field.range.min" :max="field.range.max">
      </template>
      <input v-else-if="typeof field.value === 'number'" v-model.number="field.model.value" type="number">
      <input v-else v-model="field.model.value" type="text">
    </label>
    <div v-if="flags.length" class="flags">
      <label v-for="field in flags" :key="field.key" :title="description(field.key)">
        <input v-model="field.model.value" type="checkbox">{{ demo(field.key) }}
      </label>
    </div>
  </section>
</template>
