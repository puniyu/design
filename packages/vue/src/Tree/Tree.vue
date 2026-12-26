<script setup lang="ts">
import { useI18n } from '../i18n'
import { computed, nextTick, ref, useId } from 'vue'

type Value = string | number
interface Item {
  value: Value
  label: string
  children?: readonly Item[]
  disabled?: boolean
}
interface Row {
  item: Item
  parent?: Value
  level: number
  position: number
  size: number
  open?: boolean
}
const { t } = useI18n()
const { items, label } = defineProps<{ items: readonly Item[]; label?: string }>()
const selected = defineModel<Value>()
const expanded = defineModel<Value[]>('expanded', { default: () => [] })
const id = useId()
const focus = ref<Value>()
const visible = computed(() => {
  const rows: Row[] = []
  const expandedValues = new Set(expanded.value)
  function visit(nodes: readonly Item[], level: number, parent?: Value) {
    nodes.forEach((item, index) => {
      const open = item.children?.length ? expandedValues.has(item.value) : undefined
      rows.push({ item, parent, level, position: index + 1, size: nodes.length, open })
      if (open && item.children) visit(item.children, level + 1, item.value)
    })
  }
  visit(items, 1)
  return rows
})
const enabled = computed(() => visible.value.filter(row => !row.item.disabled))
const indices = computed(() => new Map(enabled.value.map((row, index) => [row.item.value, index])))
const activeIndex = computed(() => (focus.value !== undefined ? indices.value.get(focus.value) : undefined)
  ?? (selected.value !== undefined ? indices.value.get(selected.value) : undefined) ?? 0)
const active = computed(() => enabled.value[activeIndex.value])

function nodeId(value: Value) {
  return `${id}-${typeof value}-${encodeURIComponent(value)}`
}

function toggle(row: Row) {
  focus.value = row.item.value
  expanded.value = row.open ? expanded.value.filter(value => value !== row.item.value) : [...expanded.value, row.item.value]
}

function navigate(event: KeyboardEvent) {
  if (event.altKey || event.ctrlKey || event.metaKey) return
  const row = active.value
  if (!row) return
  const rows = enabled.value
  const index = activeIndex.value
  let next: Row | undefined
  switch (event.key) {
    case 'Home': next = rows[0]; break
    case 'End': next = rows[rows.length - 1]; break
    case 'ArrowDown': next = rows[index + 1]; break
    case 'ArrowUp': next = rows[index - 1]; break
    case 'ArrowRight':
      if (row.open === false) toggle(row)
      else if (row.open) next = rows.find(child => child.parent === row.item.value)
      break
    case 'ArrowLeft':
      if (row.open) toggle(row)
      else if (row.parent !== undefined) next = rows[indices.value.get(row.parent) ?? -1]
      break
    case 'Enter':
    case ' ': selected.value = row.item.value; break
    default: return
  }
  event.preventDefault()
  if (!next) return
  focus.value = next.item.value
  const target = nodeId(next.item.value)
  nextTick(() => document.getElementById(target)?.scrollIntoView({ block: 'nearest' }))
}
</script>

<template>
  <div
    class="p-tree"
    role="tree"
    tabindex="0"
    :aria-label="label ?? t('tree.label')"
    :aria-activedescendant="active && nodeId(active.item.value)"
    @keydown="navigate"
  >
    <div
      v-for="row in visible"
      v-memo="[row, row.item.value, row.item.label, row.item.disabled, row === active, selected === row.item.value]"
      :id="nodeId(row.item.value)"
      :key="row.item.value"
      role="treeitem"
      data-size="md"
      :data-active="row === active"
      :aria-level="row.level"
      :aria-posinset="row.position"
      :aria-setsize="row.size"
      :aria-disabled="row.item.disabled"
      :aria-expanded="row.open"
      :aria-selected="selected === row.item.value"
      :style="{ paddingInlineStart: row.level === 1 ? 0 : `calc(${row.level - 1} * var(--p-spacing-lg))` }"
      @click="!row.item.disabled && (focus = selected = row.item.value)"
    >
      <span v-if="row.open !== undefined" aria-hidden="true" @click.stop="!row.item.disabled && toggle(row)">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M9 6l6 6-6 6" /></svg>
      </span>
      <span v-else aria-hidden="true" />
      {{ row.item.label }}
    </div>
  </div>
</template>
