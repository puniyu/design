<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'button.title', group: 'group.basics', order: 10, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { useDemoDefault } from '@/i18n/demo'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { attributes, sizes, type Size } from '@/components/Playground/definePlayground'

const variants = ['primary', 'secondary', 'ghost', 'danger'] as const
const controls = { variant: variants, size: sizes, loading: false, disabled: false }
const presets = [
  { text: 'button.save', variant: 'primary' },
  { text: 'button.cancel', variant: 'secondary' },
  { text: 'button.edit', variant: 'ghost' },
  { text: 'button.delete', variant: 'danger' },
] as const
const icon = ref(false)
type Variant = typeof variants[number]
const sample = ref('button.saveChanges')
const defaults = { text: 'button.saveChanges', variant: variants[0] as Variant, size: sizes.default as Size, loading: false, disabled: false }
const state = ref({ ...defaults, text: demo(sample.value) })
const resetText = useDemoDefault(state, 'text', () => demo(sample.value))

function choose(preset: { text: string, variant: Variant } = defaults, add = false) {
  icon.value = add
  sample.value = preset.text
  state.value = { ...defaults, ...preset, size: add ? 'sm' : 'md' }
  resetText()
}

const path = 'M12 5v14M5 12h14'
const iconProps = computed(() => {
  const { text, ...props } = state.value
  return { ...props, 'aria-label': text.trim() || demo('button.add') }
})
const example = computed(() => icon.value ? `<PButton${attributes(iconProps.value)}>
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
    <path d="${path}" />
  </svg>
</PButton>` : undefined)

const label = computed(() => state.value.text.trim() || (icon.value ? demo('button.add') : demo(defaults.text)))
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
    :text="icon ? demo('button.add') : demo('button.saveChanges')" :text-label="icon ? demo('button.accessibleName') : demo('button.buttonText')" @reset="choose()">
    <template v-if="icon" #default>
      <PButton v-bind="iconProps">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path :d="path" /></svg>
      </PButton>
    </template>
    <template #presets>
      <PButton v-for="item in presets" :key="item.variant" :variant="item.variant" @click="choose(item)">{{ demo(item.text) }}</PButton>
      <PButton variant="secondary" size="sm" :aria-label="demo('button.add')" @click="choose({ text: 'button.add', variant: 'secondary' }, true)">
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
      <output>%%markup:button.clicked%% {clicks} %%markup:button.times%%</output>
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
      <output>%%markup:button.clicked%% {clicks} %%markup:button.times%%</output>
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
    .on_press(|| println!("%%rust:button.clicked%%"))
</example>

<example framework="nsh" variant="icon">
use puniyu_design::{ButtonVariant, Size, button, styles::color};

button("+")
    .aria_label(%%text%%)
    .variant(ButtonVariant::%%variant%%)
    .size(Size::%%size%%)
    .loading(%%loading%%)
    .disabled(%%disabled%%)
    .on_press(|| println!("%%rust:button.clicked%%"))
</example>

<example framework="flutter">
PButton(
  variant: PButtonVariant.%%variant%%,
  size: PSize.%%size%%,
  loading: %%loading%%,
  disabled: %%disabled%%,
  onPressed: () => debugPrint('%%dart:button.clicked%%'),
  child: const Text(%%text%%),
)
</example>

<example framework="flutter" variant="icon">
PButton.icon(
  variant: PButtonVariant.%%variant%%,
  size: PSize.%%size%%,
  loading: %%loading%%,
  disabled: %%disabled%%,
  onPressed: () => debugPrint('%%dart:button.clicked%%'),
  icon: const Icon(Icons.add),
  label: %%text%%,
)
</example>
