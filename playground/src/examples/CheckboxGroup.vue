<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: 'checkboxGroup.title', group: 'group.form', order: 78, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PCheckboxGroup } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const items = [
  { value: 0, get label() { return demo('checkboxGroup.email') } },
  { value: 1, get label() { return demo('checkboxGroup.sms') }, disabled: true },
  { value: 2, get label() { return demo('checkboxGroup.inbox') } },
]
const presets = ['checkboxGroup.email', 'checkboxGroup.emailAndInbox', 'checkboxGroup.deselectAll', 'checkboxGroup.disabled'] as const
const value = ref<number[]>([0])
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  value.value = preset === 'checkboxGroup.emailAndInbox' ? [0, 2] : preset === 'checkboxGroup.deselectAll' ? [] : [0]
  values.value = { size: 'md', disabled: preset === 'checkboxGroup.disabled' }
}

const tokens = computed(() => ({
  attrs: formAttrs(values.value),
  items: JSON.stringify(items),
  value: JSON.stringify(value.value),
}))

const setupCode = computed(() => `import { ref } from 'vue'

const items = ${tokens.value.items}
const value = ref<number[]>(${tokens.value.value})`)

const example = computed(() => `<PCheckboxGroup v-model="value" :items="items" name="notify" aria-label="${escapeMarkup(demo('checkboxGroup.notificationMethods'))}"${tokens.value.attrs} />`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <PCheckboxGroup v-model="value" :items="items" name="notify" :aria-label="demo('checkboxGroup.notificationMethods')" v-bind="values" />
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
  label: '%%dart:checkboxGroup.notificationMethods%%', value: value,
  size: PSize.%%enum:size%%, disabled: %%dart:disabled%%,
  items: const [
    POption(value: 0, label: '%%dart:checkboxGroup.email%%'),
    POption(value: 1, label: '%%dart:checkboxGroup.sms%%', disabled: true),
    POption(value: 2, label: '%%dart:checkboxGroup.inbox%%'),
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
  return <PCheckboxGroup value={value} onValueChange={setValue} items={items} name="notify" aria-label="%%markup:checkboxGroup.notificationMethods%%"%%attrs%% />
}
</example>

<example framework="nsh">
use puniyu_design::{checkbox_group, ChoiceOption, Size};

{
    let value = signal(%%value%%.to_vec());
    let items = [
        ChoiceOption::new(0, "%%rust:checkboxGroup.email%%"),
        ChoiceOption::new(1, "%%rust:checkboxGroup.sms%%").disabled(true),
        ChoiceOption::new(2, "%%rust:checkboxGroup.inbox%%"),
    ];
    checkbox_group("%%rust:checkboxGroup.notificationMethods%%", items, value)
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>
