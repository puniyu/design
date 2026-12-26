<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: '分段控制器', group: '表单', order: 81, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PSegmented } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const items = [
  { value: 0, get label() { return demo('列表') } },
  { value: 1, get label() { return demo('日历') }, disabled: true },
  { value: 2, get label() { return demo('网格') } },
]
const presets = ['列表', '网格', '禁用'] as const
const value = ref<number>(0)
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  value.value = preset === '网格' ? 2 : 0
  values.value = { size: 'md', disabled: preset === '禁用' }
}

const tokens = computed(() => ({
  attrs: formAttrs(values.value),
  items: JSON.stringify(items),
  value: JSON.stringify(value.value),
}))

const setupCode = computed(() => `import { ref } from 'vue'

const items = ${tokens.value.items}
const value = ref<number>(${tokens.value.value})`)

const example = computed(() => `<PSegmented v-model="value" :items="items" name="view" aria-label="${demo('视图')}"${tokens.value.attrs} />`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <PSegmented v-model="value" :items="items" name="view" :aria-label="demo('视图')" v-bind="values" />
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ demo(preset) }}</PButton>
    </template>
  </Playground>
</template>

<example framework="flutter">
int value = %%dart:value%%;
// ---
PSegmented<int>(
  label: '视图', value: value,
  size: PSize.%%enum:size%%, disabled: %%dart:disabled%%,
  items: const [
    POption(value: 0, label: '列表'),
    POption(value: 1, label: '日历', disabled: true),
    POption(value: 2, label: '网格'),
  ],
  onChanged: (next) => setState(() => value = next),
)
</example>

<example framework="react">
import { useState } from 'react'
import { PSegmented } from '@puniyu/design/react'

const items = %%items%%

export default function Example() {
  const [value, setValue] = useState<number>(%%value%%)
  return <PSegmented value={value} onValueChange={setValue} items={items} name="view" aria-label="视图"%%attrs%% />
}
</example>

<example framework="nsh">
use puniyu_design::{segmented, ChoiceOption, Size};

{
    let value = signal(%%value%%);
    let items = [
        ChoiceOption::new(0, "列表"),
        ChoiceOption::new(1, "日历").disabled(true),
        ChoiceOption::new(2, "网格"),
    ];
    segmented("视图", items, value)
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>
