<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: 'autocomplete.title', group: 'group.form', order: 82, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PAutocomplete } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const options = computed(() => ['autocomplete.hangzhou', 'autocomplete.guangzhou', 'autocomplete.suzhou', 'autocomplete.shanghai'].map(demo))
const presets = ['autocomplete.blank', 'autocomplete.matchZhou', 'autocomplete.shanghai', 'autocomplete.disabled'] as const
const sample = ref('')
const edited = ref<string>()
const value = computed({
  get: () => edited.value ?? demo(sample.value),
  set: (text: string) => { edited.value = text },
})
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  sample.value = preset === 'autocomplete.matchZhou' ? 'autocomplete.zhou' : preset === 'autocomplete.shanghai' ? 'autocomplete.shanghai' : ''
  edited.value = undefined
  values.value = { size: 'md', disabled: preset === 'autocomplete.disabled' }
}

const tokens = computed(() => ({
  attrs: formAttrs(values.value),
  options: JSON.stringify(options.value),
  value: JSON.stringify(value.value),
}))

const setupCode = computed(() => `import { ref } from 'vue'

const options = ${tokens.value.options}
const value = ref<string>(${tokens.value.value})`)

const example = computed(() => `<label for="autocomplete">${escapeMarkup(demo('autocomplete.city'))}</label>
<PAutocomplete id="autocomplete" v-model="value" :options="options"${tokens.value.attrs} />`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <label for="autocomplete">{{ demo('autocomplete.city') }}</label>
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
    <label htmlFor="autocomplete">%%markup:autocomplete.city%%</label>
    <PAutocomplete id="autocomplete" value={value} onValueChange={setValue} options={options}%%attrs%% />
  </>
}
</example>

<example framework="flutter">
String value = %%dart:value%%;
// ---
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
  const Text('%%dart:autocomplete.city%%'),
  const SizedBox(height: 8),
  PAutocomplete(
    label: '%%dart:autocomplete.city%%',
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
    autocomplete("%%rust:autocomplete.city%%", %%options%%, value)
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>
