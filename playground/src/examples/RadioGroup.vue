<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: 'radioGroup.title', group: 'group.form', order: 79, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PRadioGroup } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const items = [
  { value: 0, get label() { return demo('radioGroup.pickup') } },
  { value: 1, get label() { return demo('radioGroup.express') }, disabled: true },
  { value: 2, get label() { return demo('radioGroup.courier') } },
]
const presets = ['radioGroup.pickup', 'radioGroup.courier', 'radioGroup.disabled'] as const
const value = ref<number>(0)
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  value.value = preset === 'radioGroup.courier' ? 2 : 0
  values.value = { size: 'md', disabled: preset === 'radioGroup.disabled' }
}

const tokens = computed(() => ({
  attrs: formAttrs(values.value),
  items: JSON.stringify(items),
  value: JSON.stringify(value.value),
}))

const setupCode = computed(() => `import { ref } from 'vue'

const items = ${tokens.value.items}
const value = ref<number>(${tokens.value.value})`)

const example = computed(() => `<PRadioGroup v-model="value" :items="items" name="delivery" aria-label="${escapeMarkup(demo('radioGroup.deliveryMethod'))}"${tokens.value.attrs} />`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <PRadioGroup v-model="value" :items="items" name="delivery" :aria-label="demo('radioGroup.deliveryMethod')" v-bind="values" />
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
  label: '%%dart:radioGroup.deliveryMethod%%', value: value,
  size: PSize.%%enum:size%%, disabled: %%dart:disabled%%,
  items: const [
    POption(value: 0, label: '%%dart:radioGroup.pickup%%'),
    POption(value: 1, label: '%%dart:radioGroup.express%%', disabled: true),
    POption(value: 2, label: '%%dart:radioGroup.courier%%'),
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
  return <PRadioGroup value={value} onValueChange={setValue} items={items} name="delivery" aria-label="%%markup:radioGroup.deliveryMethod%%"%%attrs%% />
}
</example>

<example framework="nsh">
use puniyu_design::{radio_group, ChoiceOption, Size};

{
    let value = signal(%%value%%);
    let items = [
        ChoiceOption::new(0, "%%rust:radioGroup.pickup%%"),
        ChoiceOption::new(1, "%%rust:radioGroup.express%%").disabled(true),
        ChoiceOption::new(2, "%%rust:radioGroup.courier%%"),
    ];
    radio_group("%%rust:radioGroup.deliveryMethod%%", items, value)
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>
