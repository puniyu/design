<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: '单选框组', group: '表单', order: 79, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PRadioGroup } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const items = [
  { value: 0, get label() { return demo('自提') } },
  { value: 1, get label() { return demo('闪送') }, disabled: true },
  { value: 2, get label() { return demo('快递') } },
]
const presets = ['自提', '快递', '禁用'] as const
const value = ref<number>(0)
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  value.value = preset === '快递' ? 2 : 0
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

const example = computed(() => `<PRadioGroup v-model="value" :items="items" name="delivery" aria-label="${demo('配送方式')}"${tokens.value.attrs} />`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <PRadioGroup v-model="value" :items="items" name="delivery" :aria-label="demo('配送方式')" v-bind="values" />
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ demo(preset) }}</PButton>
    </template>
  </Playground>
</template>

<example framework="flutter">
int value = %%dart:value%%;
// ---
PRadioGroup<int>(
  label: '配送方式', value: value,
  size: PSize.%%enum:size%%, disabled: %%dart:disabled%%,
  items: const [
    POption(value: 0, label: '自提'),
    POption(value: 1, label: '闪送', disabled: true),
    POption(value: 2, label: '快递'),
  ],
  onChanged: (next) => setState(() => value = next),
)
</example>

<example framework="react">
import { useState } from 'react'
import { PRadioGroup } from '@puniyu/design/react'

const items = %%items%%

export default function Example() {
  const [value, setValue] = useState<number>(%%value%%)
  return <PRadioGroup value={value} onValueChange={setValue} items={items} name="delivery" aria-label="配送方式"%%attrs%% />
}
</example>

<example framework="nsh">
use puniyu_design::{radio_group, ChoiceOption, Size};

{
    let value = signal(%%value%%);
    let items = [
        ChoiceOption::new(0, "自提"),
        ChoiceOption::new(1, "闪送").disabled(true),
        ChoiceOption::new(2, "快递"),
    ];
    radio_group("配送方式", items, value)
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>
