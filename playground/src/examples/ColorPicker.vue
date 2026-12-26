<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: 'colorPicker.title', group: 'group.form', order: 85, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PColorPicker } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const presets = ['colorPicker.cherryPink', 'colorPicker.blue', 'colorPicker.green', 'colorPicker.disabled'] as const
const value = ref<string>('#cc4477')
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  value.value = preset === 'colorPicker.blue' ? '#2563eb' : preset === 'colorPicker.green' ? '#16835c' : '#cc4477'
  values.value = { size: 'md', disabled: preset === 'colorPicker.disabled' }
}

const tokens = computed(() => ({
  attrs: formAttrs(values.value),
  value: JSON.stringify(value.value),
}))

const setupCode = computed(() => `import { ref } from 'vue'

const value = ref<string>(${tokens.value.value})`)

const example = computed(() => `<label for="colorpicker">${escapeMarkup(demo('colorPicker.themeColor'))}</label>
<PColorPicker id="colorpicker" v-model="value"${tokens.value.attrs} />`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <label for="colorpicker">{{ demo('colorPicker.themeColor') }}</label>
      <PColorPicker id="colorpicker" v-model="value" v-bind="values" />
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ demo(preset) }}</PButton>
    </template>
  </Playground>
</template>

<example framework="nsh">
use puniyu_design::{color_picker, Size};
{
    let value = signal(%%value%%.to_string());
    view().w_full().max_w(px(320.)).gap(px(8.))
        .child(text("%%rust:colorPicker.themeColor%%"))
        .child(color_picker(value).label("%%rust:colorPicker.themeColor%%").size(Size::%%nshSize%%).disabled(%%nsh:disabled%%))
}
</example>

<example framework="react">
import { useState } from 'react'
import { PColorPicker } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState<string>(%%value%%)
  return <>
    <label htmlFor="colorpicker">%%markup:colorPicker.themeColor%%</label>
    <PColorPicker id="colorpicker" value={value} onValueChange={setValue}%%attrs%% />
  </>
}
</example>

<example framework="flutter">
String value = %%dart:value%%;
// ---
PColorPicker(
  label: '%%dart:colorPicker.themeColor%%',
  value: value,
  size: PSize.%%enum:size%%,
  disabled: %%dart:disabled%%,
  onChanged: (next) => setState(() => value = next),
)
</example>
