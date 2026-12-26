<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: '自动补全', group: '表单', order: 82, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PAutocomplete } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const options = computed(() => ['杭州', '广州', '苏州', '上海'].map(demo))
const presets = ['空白', '匹配州', '上海', '禁用'] as const
const sample = ref('')
const edited = ref<string>()
const value = computed({
  get: () => edited.value ?? demo(sample.value),
  set: (text: string) => { edited.value = text },
})
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  sample.value = preset === '匹配州' ? '州' : preset === '上海' ? '上海' : ''
  edited.value = undefined
  values.value = { size: 'md', disabled: preset === '禁用' }
}

const tokens = computed(() => ({
  attrs: formAttrs(values.value),
  options: JSON.stringify(options.value),
  value: JSON.stringify(value.value),
}))

const setupCode = computed(() => `import { ref } from 'vue'

const options = ${tokens.value.options}
const value = ref<string>(${tokens.value.value})`)

const example = computed(() => `<label for="autocomplete">${demo('城市')}</label>
<PAutocomplete id="autocomplete" v-model="value" :options="options"${tokens.value.attrs} />`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <label for="autocomplete">{{ demo('城市') }}</label>
      <PAutocomplete id="autocomplete" v-model="value" :options="options" v-bind="values" />
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ demo(preset) }}</PButton>
    </template>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PAutocomplete } from '@puniyu/design/react'

const options = %%options%%

export default function Example() {
  const [value, setValue] = useState<string>(%%value%%)
  return <>
    <label htmlFor="autocomplete">城市</label>
    <PAutocomplete id="autocomplete" value={value} onValueChange={setValue} options={options}%%attrs%% />
  </>
}
</example>

<example framework="flutter">
String value = %%dart:value%%;
// ---
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
  const Text('城市'),
  const SizedBox(height: 8),
  PAutocomplete(
    label: '城市',
    options: %%dart:options%%,
    value: value,
    size: PSize.%%enum:size%%,
    disabled: %%dart:disabled%%,
    onChanged: (next) => setState(() => value = next),
  ),
])
</example>

<example framework="nsh">
use puniyu_design::{autocomplete, Size};

{
    let value = signal(%%value%%.to_owned());
    autocomplete("城市", %%options%%, value)
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>
