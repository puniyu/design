<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: 'treeSelect.title', group: 'group.form', order: 84, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PTreeSelect } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const items = [
  { get label() { return demo('treeSelect.design') }, value: 'design', children: [{ get label() { return demo('treeSelect.icons') }, value: 'icons', disabled: true }, { get label() { return demo('treeSelect.colors') }, value: 'colors' }] },
  { get label() { return demo('treeSelect.development') }, value: 'dev', children: [{ get label() { return demo('treeSelect.components') }, value: 'components' }] },
]
const presets = ['treeSelect.noneSelected', 'treeSelect.colors', 'treeSelect.components', 'treeSelect.disabled'] as const
const value = ref<string | number | undefined>(undefined)
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  value.value = preset === 'treeSelect.colors' ? 'colors' : preset === 'treeSelect.components' ? 'components' : undefined
  values.value = { size: 'md', disabled: preset === 'treeSelect.disabled' }
}

const tokens = computed(() => ({
  attrs: formAttrs(values.value),
  items: JSON.stringify(items),
  value: JSON.stringify(value.value) ?? 'undefined',
}))

const setupCode = computed(() => `import { ref } from 'vue'

const items = ${tokens.value.items}
const value = ref<string | number | undefined>(${tokens.value.value})`)

const example = computed(() => `<label for="treeselect">${escapeMarkup(demo('treeSelect.contents'))}</label>
<PTreeSelect id="treeselect" v-model="value" :items="items" label="${escapeMarkup(demo('treeSelect.contents'))}"${tokens.value.attrs} />`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <label for="treeselect">{{ demo('treeSelect.contents') }}</label>
      <PTreeSelect id="treeselect" v-model="value" :items="items" :label="demo('treeSelect.contents')" v-bind="values" />
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ demo(preset) }}</PButton>
    </template>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PTreeSelect } from '@puniyu/design/react'

const items = %%items%%

export default function Example() {
  const [value, setValue] = useState<string | number | undefined>(%%value%%)
  return <>
    <label htmlFor="treeselect">%%markup:treeSelect.contents%%</label>
    <PTreeSelect id="treeselect" value={value} onValueChange={setValue} items={items} label="%%markup:treeSelect.contents%%"%%attrs%% />
  </>
}
</example>

<example framework="flutter">
String? value = %%dart:value%%;
// ---
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
  const Text('%%dart:treeSelect.contents%%'),
  const SizedBox(height: 8),
  PTreeSelect<String>(
    label: '%%dart:treeSelect.contents%%',
    items: const [
      POption(value: 'design', label: '%%dart:treeSelect.design%%', children: [
        POption(value: 'icons', label: '%%dart:treeSelect.icons%%', disabled: true),
        POption(value: 'colors', label: '%%dart:treeSelect.colors%%'),
      ]),
      POption(value: 'dev', label: '%%dart:treeSelect.development%%', children: [
        POption(value: 'components', label: '%%dart:treeSelect.components%%'),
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
use puniyu_design::{tree_select, ChoiceOption, Size};

{
    let undefined = "";
    let initial = %%value%%;
    let value = signal((initial != undefined).then_some(initial));
    let items = [
        ChoiceOption::new("design", "%%rust:treeSelect.design%%").children([
            ChoiceOption::new("icons", "%%rust:treeSelect.icons%%").disabled(true),
            ChoiceOption::new("colors", "%%rust:treeSelect.colors%%"),
        ]),
        ChoiceOption::new("dev", "%%rust:treeSelect.development%%").children([ChoiceOption::new("components", "%%rust:treeSelect.components%%")]),
    ];
    tree_select("%%rust:treeSelect.contents%%", items, value)
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>
