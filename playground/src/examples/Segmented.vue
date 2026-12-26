<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: 'segmented.title', group: 'group.form', order: 81, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PSegmented } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const items = [
  { value: 0, get label() { return demo('segmented.list') } },
  { value: 1, get label() { return demo('segmented.calendar') }, disabled: true },
  { value: 2, get label() { return demo('segmented.grid') } },
]
const presets = ['segmented.list', 'segmented.grid', 'segmented.disabled'] as const
const value = ref<number>(0)
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  value.value = preset === 'segmented.grid' ? 2 : 0
  values.value = { size: 'md', disabled: preset === 'segmented.disabled' }
}

const tokens = computed(() => ({
  attrs: formAttrs(values.value),
  items: JSON.stringify(items),
  value: JSON.stringify(value.value),
}))

const setupCode = computed(() => `import { ref } from 'vue'

const items = ${tokens.value.items}
const value = ref<number>(${tokens.value.value})`)

const example = computed(() => `<PSegmented v-model="value" :items="items" name="view" aria-label="${escapeMarkup(demo('segmented.view'))}"${tokens.value.attrs} />`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <PSegmented v-model="value" :items="items" name="view" :aria-label="demo('segmented.view')" v-bind="values" />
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
  label: '%%dart:segmented.view%%', value: value,
  size: PSize.%%enum:size%%, disabled: %%dart:disabled%%,
  items: const [
    POption(value: 0, label: '%%dart:segmented.list%%'),
    POption(value: 1, label: '%%dart:segmented.calendar%%', disabled: true),
    POption(value: 2, label: '%%dart:segmented.grid%%'),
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
  return <PSegmented value={value} onValueChange={setValue} items={items} name="view" aria-label="%%markup:segmented.view%%"%%attrs%% />
}
</example>

<example framework="nsh">
use puniyu_design::{segmented, ChoiceOption, Size};

{
    let value = signal(%%value%%);
    let items = [
        ChoiceOption::new(0, "%%rust:segmented.list%%"),
        ChoiceOption::new(1, "%%rust:segmented.calendar%%").disabled(true),
        ChoiceOption::new(2, "%%rust:segmented.grid%%"),
    ];
    segmented("%%rust:segmented.view%%", items, value)
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>
