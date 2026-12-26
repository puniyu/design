<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: '颜色选择器', group: '表单', order: 85, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PColorPicker } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const presets = ['樱粉', '蓝色', '绿色', '禁用'] as const
const value = ref<string>('#cc4477')
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  value.value = preset === '蓝色' ? '#2563eb' : preset === '绿色' ? '#16835c' : '#cc4477'
  values.value = { size: 'md', disabled: preset === '禁用' }
}

const tokens = computed(() => ({
  attrs: formAttrs(values.value),
  value: JSON.stringify(value.value),
}))

const setupCode = computed(() => `import { ref } from 'vue'

const value = ref<string>(${tokens.value.value})`)

const example = computed(() => `<label for="colorpicker">${demo('主题色')}</label>
<PColorPicker id="colorpicker" v-model="value"${tokens.value.attrs} />`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <label for="colorpicker">{{ demo('主题色') }}</label>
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
        .child(text("主题色"))
        .child(color_picker(value).label("主题色").size(Size::%%nshSize%%).disabled(%%nsh:disabled%%))
}
</example>

<example framework="react">
import { useState } from 'react'
import { PColorPicker } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState<string>(%%value%%)
  return <>
    <label htmlFor="colorpicker">主题色</label>
    <PColorPicker id="colorpicker" value={value} onValueChange={setValue}%%attrs%% />
  </>
}
</example>

<example framework="flutter">
String value = %%dart:value%%;
// ---
PColorPicker(
  label: '主题色',
  value: value,
  size: PSize.%%enum:size%%,
  disabled: %%dart:disabled%%,
  onChanged: (next) => setState(() => value = next),
)
</example>
