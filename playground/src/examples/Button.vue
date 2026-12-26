<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '按钮', group: '基础', order: 10, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PButton } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { attributes, sizes, type Size } from '@/components/Playground/definePlayground'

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

const label = computed(() => state.value.text.trim() || (icon.value ? '添加' : defaults.text))
const tokens = computed(() => {
  const { variant, size, loading, disabled } = state.value
  return {
    buttonAttrs: attributes(icon.value ? iconProps.value : { variant, size, loading, disabled }),
    buttonText: JSON.stringify(label.value),
  }
})
</script>

<template>
  <Playground :tokens="tokens" :variant="icon ? 'icon' : 'default'"
    v-model:values="state" :component="icon ? undefined : PButton" :controls :example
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
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton } from '@puniyu/design/react'

export default function Example() {
  const [clicks, setClicks] = useState(0)

  return (
    <>
      <PButton%%buttonAttrs%% onClick={() => setClicks(n => n + 1)}>{%%buttonText%%}</PButton>
      <output>点击 {clicks} 次</output>
    </>
  )
}
</example>

<example framework="react" variant="icon">
import { useState } from 'react'
import { PButton } from '@puniyu/design/react'

export default function Example() {
  const [clicks, setClicks] = useState(0)

  return (
    <>
      <PButton%%buttonAttrs%% onClick={() => setClicks(n => n + 1)}>
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
          <path d="M12 5v14M5 12h14" />
        </svg>
      </PButton>
      <output>点击 {clicks} 次</output>
    </>
  )
}
</example>

<example framework="nsh">
use puniyu_design::{ButtonVariant, Size, button, styles::color};

button(%%text%%)
    .variant(ButtonVariant::%%variant%%)
    .size(Size::%%size%%)
    .loading(%%loading%%)
    .disabled(%%disabled%%)
    .on_press(|| println!("点击"))
</example>

<example framework="nsh" variant="icon">
use puniyu_design::{ButtonVariant, Size, button, styles::color};

button("+")
    .aria_label(%%text%%)
    .variant(ButtonVariant::%%variant%%)
    .size(Size::%%size%%)
    .loading(%%loading%%)
    .disabled(%%disabled%%)
    .on_press(|| println!("点击"))
</example>

<example framework="flutter">
PButton(
  variant: PButtonVariant.%%variant%%,
  size: PSize.%%size%%,
  loading: %%loading%%,
  disabled: %%disabled%%,
  onPressed: () => debugPrint('点击'),
  child: const Text(%%text%%),
)
</example>

<example framework="flutter" variant="icon">
PButton.icon(
  variant: PButtonVariant.%%variant%%,
  size: PSize.%%size%%,
  loading: %%loading%%,
  disabled: %%disabled%%,
  onPressed: () => debugPrint('点击'),
  icon: const Icon(Icons.add),
  label: %%text%%,
)
</example>
