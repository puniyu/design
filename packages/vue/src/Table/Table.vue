<script setup lang="ts" generic="K extends string, T extends Record<K, string | number>">
import { useI18n } from '../i18n'
import { computed, shallowRef } from 'vue'

type Key = keyof T & string
const { t, locale } = useI18n()
const { rows, columns, rowKey, label } = defineProps<{
  rows: readonly T[]
  columns: readonly { key: Key; label: string; sortable?: boolean; numeric?: boolean }[]
  rowKey: K
  label?: string
}>()
const sort = shallowRef<{ key: Key; direction: 'ascending' | 'descending' }>()
const sorted = computed(() => {
  const order = sort.value
  if (!order || !columns.some(column => column.key === order.key && column.sortable)) return rows
  const sign = order.direction === 'ascending' ? 1 : -1
  const { compare } = new Intl.Collator(locale.value)
  return [...rows].sort((a, b) => {
    const x = a[order.key]
    const y = b[order.key]
    return sign * (typeof x === 'number' && typeof y === 'number' ? x - y : compare(String(x), String(y)))
  })
})

function toggle(key: Key) {
  const descending = sort.value?.key === key && sort.value.direction === 'ascending'
  sort.value = { key, direction: descending ? 'descending' : 'ascending' }
}
</script>

<template>
  <div class="p-table" tabindex="0" role="region" :aria-label="label ?? t('table.label')">
    <table :aria-label="label ?? t('table.label')">
      <thead>
        <tr>
          <th
            v-for="column in columns"
            :key="column.key"
            scope="col"
            :class="{ numeric: column.numeric }"
            :aria-sort="column.sortable && sort?.key === column.key ? sort.direction : undefined"
          >
            <button v-if="column.sortable" type="button" data-size="md" @click="toggle(column.key)">
              {{ column.label }}
              <span aria-hidden="true">{{ sort?.key !== column.key ? '↕' : sort.direction === 'ascending' ? '↑' : '↓' }}</span>
            </button>
            <template v-else>{{ column.label }}</template>
          </th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="row in sorted" :key="row[rowKey]">
          <td v-for="column in columns" :key="column.key" :class="{ numeric: column.numeric }">
            <slot name="cell" :row :column :value="row[column.key]">{{ row[column.key] }}</slot>
          </td>
        </tr>
        <tr v-if="!rows.length">
          <td :colspan="columns.length"><slot name="empty">{{ t('table.empty') }}</slot></td>
        </tr>
      </tbody>
    </table>
  </div>
</template>
