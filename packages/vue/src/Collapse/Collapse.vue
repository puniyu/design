<script setup lang="ts" generic="T extends { value: string | number; label: string; disabled?: boolean; content?: string }">
import { computed, useId } from 'vue'

const { items, multiple } = defineProps<{ items: readonly T[]; multiple?: boolean }>()
const model = defineModel<T['value'][]>({ default: () => [] })
const id = useId()
const opened = computed(() => multiple ? new Set(model.value) : undefined)

function headerId(value: T['value']) {
  return `${id}-${typeof value}-${encodeURIComponent(value)}`
}

function open(value: T['value']) {
  return opened.value ? opened.value.has(value) : model.value[0] === value
}

function toggle(value: T['value']) {
  if (!multiple) model.value = open(value) ? [] : [value]
  else model.value = open(value) ? model.value.filter(key => key !== value) : [...model.value, value]
}
</script>

<template>
  <div class="p-collapse">
    <div v-for="item in items" :key="item.value">
      <h3>
        <button
          :id="headerId(item.value)"
          type="button"
          data-size="md"
          :aria-expanded="open(item.value)"
          :aria-controls="'panel-' + headerId(item.value)"
          :disabled="item.disabled"
          @click="toggle(item.value)"
        >
          {{ item.label }}
          <span aria-hidden="true">{{ open(item.value) ? '−' : '+' }}</span>
        </button>
      </h3>
      <div
        :id="'panel-' + headerId(item.value)"
        role="region"
        :aria-labelledby="headerId(item.value)"
        :hidden="!open(item.value)"
      >
        <slot :item>{{ item.content }}</slot>
      </div>
    </div>
  </div>
</template>
