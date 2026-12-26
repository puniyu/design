<script setup lang="ts">
import { computed, type WritableComputedRef } from 'vue'
import { t } from '@/locale'
import type { Values } from './definePlayground'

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
const slotText = defineModel<Values[string]>({ required: true })
const flags = computed(() => fields.filter(field => typeof field.value === 'boolean'))
const inputs = computed(() => fields.filter(field => typeof field.value !== 'boolean'))
</script>

<template>
  <section class="controls" :aria-label="t('属性', 'Properties', '屬性', 'プロパティ')">
    <div class="row">
      <h2>{{ t('属性', 'Properties', '屬性', 'プロパティ') }}</h2>
      <button v-if="reset" class="tool" type="button" @click="reset()">
        <svg viewBox="0 0 24 24" aria-hidden="true">
          <path d="M3 4v6h6M4 10a8 8 0 1 1 1 7" />
        </svg>
        {{ t('重置', 'Reset', '重設', 'リセット') }}
      </button>
    </div>
    <slot />
    <label v-if="text !== undefined">{{ textLabel }}<input v-model="slotText" type="text" :placeholder="text"></label>
    <label v-for="field in inputs" :key="field.key">{{ field.key }}
      <select v-if="field.options" v-model="field.model.value">
        <option v-for="option in field.options" :key="option" :value="option">{{ option }}</option>
      </select>
      <template v-else-if="field.range">
        · {{ field.model.value }}
        <input v-model.number="field.model.value" type="range" :min="field.range.min" :max="field.range.max">
      </template>
      <input v-else-if="typeof field.value === 'number'" v-model.number="field.model.value" type="number">
      <input v-else v-model="field.model.value" type="text">
    </label>
    <div v-if="flags.length" class="flags">
      <label v-for="field in flags" :key="field.key">
        <input v-model="field.model.value" type="checkbox">{{ field.key }}
      </label>
    </div>
  </section>
</template>
