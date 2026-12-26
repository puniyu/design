<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: '复选框组', group: '表单', order: 78, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PCheckboxGroup } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const items = [
  { value: 0, get label() { return demo('邮件') } },
  { value: 1, get label() { return demo('短信') }, disabled: true },
  { value: 2, get label() { return demo('站内信') } },
]
const presets = ['邮件', '邮件和站内信', '全不选', '禁用'] as const
const value = ref<number[]>([0])
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  value.value = preset === '邮件和站内信' ? [0, 2] : preset === '全不选' ? [] : [0]
  values.value = { size: 'md', disabled: preset === '禁用' }
}

const tokens = computed(() => ({
  attrs: formAttrs(values.value),
  items: JSON.stringify(items),
  value: JSON.stringify(value.value),
}))

const setupCode = computed(() => `import { ref } from 'vue'

const items = ${tokens.value.items}
const value = ref<number[]>(${tokens.value.value})`)

const example = computed(() => `<PCheckboxGroup v-model="value" :items="items" name="notify" aria-label="${demo('通知方式')}"${tokens.value.attrs} />`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <PCheckboxGroup v-model="value" :items="items" name="notify" :aria-label="demo('通知方式')" v-bind="values" />
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ demo(preset) }}</PButton>
    </template>
  </Playground>
</template>

<example framework="flutter">
List<int> value = %%dart:value%%;
// ---
PCheckboxGroup<int>(
  label: '通知方式', value: value,
  size: PSize.%%enum:size%%, disabled: %%dart:disabled%%,
  items: const [
    POption(value: 0, label: '邮件'),
    POption(value: 1, label: '短信', disabled: true),
    POption(value: 2, label: '站内信'),
  ],
  onChanged: (next) => setState(() => value = next),
)
</example>

<example framework="react">
import { useState } from 'react'
import { PCheckboxGroup } from '@puniyu/design/react'

const items = %%items%%

export default function Example() {
  const [value, setValue] = useState<number[]>(%%value%%)
  return <PCheckboxGroup value={value} onValueChange={setValue} items={items} name="notify" aria-label="通知方式"%%attrs%% />
}
</example>

<example framework="nsh">
use puniyu_design::{checkbox_group, ChoiceOption, Size};

{
    let value = signal(%%value%%.to_vec());
    let items = [
        ChoiceOption::new(0, "邮件"),
        ChoiceOption::new(1, "短信").disabled(true),
        ChoiceOption::new(2, "站内信"),
    ];
    checkbox_group("通知方式", items, value)
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>
