<script lang="ts">
import { sizes, type DemoMeta, type Size } from '@/components/Demo/defineDemo'

export const meta = { title: '按钮', group: '基础', order: 10, custom: true } satisfies DemoMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PButton } from '@puniyu/design'
import DemoPanel from '@/components/Demo/index.vue'
import { attributes } from '@/components/Demo/codegen'

const variants = ['primary', 'secondary', 'ghost', 'danger'] as const
const controls = { variant: variants, size: sizes, loading: false, disabled: false }
const presets = [
  { text: '保存', variant: 'primary' },
  { text: '取消', variant: 'secondary' },
  { text: '编辑', variant: 'ghost' },
  { text: '删除', variant: 'danger' },
] as const
const clicks = ref(0)
const icon = ref(false)
type Variant = typeof variants[number]
const defaults = { text: '保存更改', variant: variants[0] as Variant, size: sizes.default as Size, loading: false, disabled: false }
const state = ref({ ...defaults })

function choose(preset: { text: string, variant: Variant } = defaults, add = false) {
  icon.value = add
  clicks.value = 0
  state.value = { ...defaults, ...preset, size: add ? 'sm' : 'md' }
}

const path = 'M12 5v14M5 12h14'
const iconProps = computed(() => {
  const { text, ...props } = state.value
  return { ...props, 'aria-label': text.trim() || '添加' }
})
const example = computed(() => icon.value ? `<PButton${attributes(iconProps.value)}>
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
    <path d="${path}" />
  </svg>
</PButton>` : undefined)
</script>

<template>
  <DemoPanel v-model:values="state" :component="icon ? undefined : PButton" :controls :example
    :text="icon ? '添加' : '保存更改'" :text-label="icon ? '无障碍名称' : '按钮文字'" @preview-click="clicks++" @reset="choose()">
    <template v-if="icon" #default>
      <PButton v-bind="iconProps" @click="clicks++">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path :d="path" /></svg>
      </PButton>
    </template>
    <template #status><output>点击 {{ clicks }} 次</output></template>
    <template #presets>
      <PButton v-for="item in presets" :key="item.variant" :variant="item.variant" @click="choose(item)">{{ item.text }}</PButton>
      <PButton variant="secondary" size="sm" aria-label="添加" @click="choose({ text: '添加', variant: 'secondary' }, true)">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path :d="path" /></svg>
      </PButton>
    </template>
  </DemoPanel>
</template>
