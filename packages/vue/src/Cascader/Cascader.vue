<script setup lang="ts" generic="T extends string | number">
import { useI18n } from '../i18n'
import { computed, nextTick } from 'vue'

type Item = { label: string, value: T, disabled?: boolean, children?: readonly Item[] }
const { options, label: customLabel, size = 'md' } = defineProps<{
  options: readonly Item[]
  label?: string
  size?: 'sm' | 'md' | 'lg'
  disabled?: boolean
  required?: boolean
  name?: string
  form?: string
  id?: string
}>()
const { t } = useI18n()
const label = computed(() => customLabel ?? t('select.cascader'))
const model = defineModel<T[]>({ required: true })
const levels = computed(() => {
  const result = []
  let choices = options
  while (true) {
    const index = choices.findIndex(item => item.value === model.value[result.length])
    result.push({ choices, index })
    const children = choices[index]?.children
    if (!children?.length) break
    choices = children
  }
  return result
})

async function change(event: Event, level: number, choices: readonly Item[]) {
  const path = model.value.slice(0, level)
  const item = choices[(event.target as HTMLSelectElement).selectedIndex - 1]
  if (item) path.push(item.value)
  model.value = path
  await nextTick()
  const current = levels.value[level]
  if (current) (event.target as HTMLSelectElement).selectedIndex = current.index + 1
}
</script>

<template>
  <div class="p-cascader" role="group" :aria-label="label">
    <select v-for="({ choices, index }, level) in levels" :key="level" :id="level === 0 ? id : undefined"
      class="p-select" :data-size="size" :aria-label="t('select.level', { label, level: level + 1 })" :disabled="disabled"
      :required="required" :form="form" :name="index >= 0 ? name : undefined" :value="choices[index]?.value ?? ''"
      @change="change($event, level, choices)">
      <option value="">{{ t('common.select') }}</option>
      <option v-for="item in choices" :key="item.value" :value="item.value" :disabled="item.disabled">{{ item.label }}</option>
    </select>
  </div>
</template>
