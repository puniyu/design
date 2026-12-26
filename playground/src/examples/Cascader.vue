<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: '级联选择', group: '表单', order: 83, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PCascader } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const options = [
  { get label() { return demo('设计') }, value: 'design', children: [{ get label() { return demo('图标') }, value: 'icons' }, { get label() { return demo('颜色') }, value: 'colors' }] },
  { get label() { return demo('开发') }, value: 'dev', children: [{ get label() { return demo('组件') }, value: 'components' }] },
]
const presets = ['未选择', '设计 · 图标', '开发 · 组件', '禁用'] as const
const value = ref<string[]>([])
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  value.value = preset === '设计 · 图标' ? ['design', 'icons'] : preset === '开发 · 组件' ? ['dev', 'components'] : []
  values.value = { size: 'md', disabled: preset === '禁用' }
}

const tokens = computed(() => ({
  attrs: formAttrs(values.value),
  options: JSON.stringify(options),
  value: JSON.stringify(value.value),
}))

const setupCode = computed(() => `import { ref } from 'vue'

const options = ${tokens.value.options}
const value = ref<string[]>(${tokens.value.value})`)

const example = computed(() => `<label for="cascader">${demo('分类')}</label>
<PCascader id="cascader" v-model="value" :options="options" label="${demo('分类')}"${tokens.value.attrs} />`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <label for="cascader">{{ demo('分类') }}</label>
      <PCascader id="cascader" v-model="value" :options="options" :label="demo('分类')" v-bind="values" />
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
    <label htmlFor="cascader">分类</label>
    <PCascader id="cascader" value={value} onValueChange={setValue} options={options} label="分类"%%attrs%% />
  </>
}
</example>

<example framework="flutter">
List<String> value = %%dart:value%%;
// ---
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
  const Text('分类'),
  const SizedBox(height: 8),
  PCascader<String>(
    label: '分类',
    options: const [
      POption(value: 'design', label: '设计', children: [
        POption(value: 'icons', label: '图标'),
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
use puniyu_design::{cascader, ChoiceOption, Size};

{
    let value = signal(%%value%%.to_vec());
    let items = [
        ChoiceOption::new("design", "设计").children([
            ChoiceOption::new("icons", "图标"),
            ChoiceOption::new("colors", "颜色"),
        ]),
        ChoiceOption::new("dev", "开发").children([ChoiceOption::new("components", "组件")]),
    ];
    cascader("分类", items, value)
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>
