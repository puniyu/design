<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: '树形选择', group: '表单', order: 84, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PTreeSelect } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const items = [
  { get label() { return demo('设计') }, value: 'design', children: [{ get label() { return demo('图标') }, value: 'icons', disabled: true }, { get label() { return demo('颜色') }, value: 'colors' }] },
  { get label() { return demo('开发') }, value: 'dev', children: [{ get label() { return demo('组件') }, value: 'components' }] },
]
const presets = ['未选择', '颜色', '组件', '禁用'] as const
const value = ref<string | number | undefined>(undefined)
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  value.value = preset === '颜色' ? 'colors' : preset === '组件' ? 'components' : undefined
  values.value = { size: 'md', disabled: preset === '禁用' }
}

const tokens = computed(() => ({
  attrs: formAttrs(values.value),
  items: JSON.stringify(items),
  value: JSON.stringify(value.value) ?? 'undefined',
}))

const setupCode = computed(() => `import { ref } from 'vue'

const items = ${tokens.value.items}
const value = ref<string | number | undefined>(${tokens.value.value})`)

const example = computed(() => `<label for="treeselect">${demo('目录')}</label>
<PTreeSelect id="treeselect" v-model="value" :items="items" label="${demo('目录')}"${tokens.value.attrs} />`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <label for="treeselect">{{ demo('目录') }}</label>
      <PTreeSelect id="treeselect" v-model="value" :items="items" :label="demo('目录')" v-bind="values" />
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
    <label htmlFor="treeselect">目录</label>
    <PTreeSelect id="treeselect" value={value} onValueChange={setValue} items={items} label="目录"%%attrs%% />
  </>
}
</example>

<example framework="flutter">
String? value = %%dart:value%%;
// ---
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
  const Text('目录'),
  const SizedBox(height: 8),
  PTreeSelect<String>(
    label: '目录',
    items: const [
      POption(value: 'design', label: '设计', children: [
        POption(value: 'icons', label: '图标', disabled: true),
        POption(value: 'colors', label: '颜色'),
      ]),
      POption(value: 'dev', label: '开发', children: [
        POption(value: 'components', label: '组件'),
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
        ChoiceOption::new("design", "设计").children([
            ChoiceOption::new("icons", "图标").disabled(true),
            ChoiceOption::new("colors", "颜色"),
        ]),
        ChoiceOption::new("dev", "开发").children([ChoiceOption::new("components", "组件")]),
    ];
    tree_select("目录", items, value)
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>
