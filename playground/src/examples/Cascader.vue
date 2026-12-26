<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: 'cascader.title', group: 'group.form', order: 83, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PCascader } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const options = [
  { get label() { return demo('cascader.design') }, value: 'design', children: [{ get label() { return demo('cascader.icons') }, value: 'icons' }, { get label() { return demo('cascader.colors') }, value: 'colors' }] },
  { get label() { return demo('cascader.development') }, value: 'dev', children: [{ get label() { return demo('cascader.components') }, value: 'components' }] },
]
const presets = ['cascader.noneSelected', 'cascader.designIcons', 'cascader.developmentComponents', 'cascader.disabled'] as const
const value = ref<string[]>([])
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  value.value = preset === 'cascader.designIcons' ? ['design', 'icons'] : preset === 'cascader.developmentComponents' ? ['dev', 'components'] : []
  values.value = { size: 'md', disabled: preset === 'cascader.disabled' }
}

const tokens = computed(() => ({
  attrs: formAttrs(values.value),
  options: JSON.stringify(options),
  value: JSON.stringify(value.value),
}))

const setupCode = computed(() => `import { ref } from 'vue'

const options = ${tokens.value.options}
const value = ref<string[]>(${tokens.value.value})`)

const example = computed(() => `<label for="cascader">${escapeMarkup(demo('cascader.category'))}</label>
<PCascader id="cascader" v-model="value" :options="options" label="${escapeMarkup(demo('cascader.category'))}"${tokens.value.attrs} />`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <label for="cascader">{{ demo('cascader.category') }}</label>
      <PCascader id="cascader" v-model="value" :options="options" :label="demo('cascader.category')" v-bind="values" />
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ demo(preset) }}</PButton>
    </template>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PCascader } from '@puniyu/design/react'

const options = %%options%%

export default function Example() {
  const [value, setValue] = useState<string[]>(%%value%%)
  return <>
    <label htmlFor="cascader">%%markup:cascader.category%%</label>
    <PCascader id="cascader" value={value} onValueChange={setValue} options={options} label="%%markup:cascader.category%%"%%attrs%% />
  </>
}
</example>

<example framework="flutter">
List<String> value = %%dart:value%%;
// ---
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
  const Text('%%dart:cascader.category%%'),
  const SizedBox(height: 8),
  PCascader<String>(
    label: '%%dart:cascader.category%%',
    options: const [
      POption(value: 'design', label: '%%dart:cascader.design%%', children: [
        POption(value: 'icons', label: '%%dart:cascader.icons%%'),
        POption(value: 'colors', label: '%%dart:cascader.colors%%'),
      ]),
      POption(value: 'dev', label: '%%dart:cascader.development%%', children: [
        POption(value: 'components', label: '%%dart:cascader.components%%'),
      ]),
    ],
    value: value,
    size: PSize.%%enum:size%%,
    disabled: %%dart:disabled%%,
    onChanged: (next) => setState(() => value = next),
  ),
])
</example>

<example framework="nsh">
use puniyu_design::{cascader, ChoiceOption, Size};

{
    let value = signal(%%value%%.to_vec());
    let items = [
        ChoiceOption::new("design", "%%rust:cascader.design%%").children([
            ChoiceOption::new("icons", "%%rust:cascader.icons%%"),
            ChoiceOption::new("colors", "%%rust:cascader.colors%%"),
        ]),
        ChoiceOption::new("dev", "%%rust:cascader.development%%").children([ChoiceOption::new("components", "%%rust:cascader.components%%")]),
    ];
    cascader("%%rust:cascader.category%%", items, value)
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>
