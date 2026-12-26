<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: 'switch.title', group: 'group.form', order: 60, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PSwitch } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const presets = ['switch.off', 'switch.on', 'switch.disabled'] as const
const enabled = ref(false)
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  enabled.value = preset !== 'switch.off'
  values.value = { size: 'md', disabled: preset === 'switch.disabled' }
}

const tokens = computed<Record<string, string>>(() => ({
  attrs: ` size="${values.value.size}"${values.value.disabled ? ' disabled' : ''}`,
  enabled: JSON.stringify(enabled.value),
}))

const setupCode = computed(() => `import { ref } from 'vue'

const enabled = ref<boolean>(${JSON.stringify(enabled.value)})`)

const example = computed(() => {
  const attrs = formAttrs(values.value)
  return `<PSwitch v-model="enabled"${attrs}>${escapeMarkup(demo('switch.autosave'))}</PSwitch>`
})
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens"
    :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <PSwitch v-model="enabled" v-bind="values">{{ demo('switch.autosave') }}</PSwitch>
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ demo(preset) }}</PButton>
    </template>
  </Playground>
</template>

<example framework="flutter">
bool enabled = %%dart:enabled%%;
// ---
PSwitch(
  label: '%%dart:switch.autosave%%', value: enabled,
  size: PSize.%%enum:size%%, disabled: %%dart:disabled%%,
  onChanged: (next) => setState(() => enabled = next),
)
</example>

<example framework="react">
import { useState } from 'react'
import { PSwitch } from '@puniyu/design/react'

export default function Example() {
  const [enabled, setEnabled] = useState(%%enabled%%)
  return (
    <PSwitch%%attrs%% checked={enabled} onChange={event => setEnabled(event.currentTarget.checked)}>%%markup:switch.autosave%%</PSwitch>
  )
}
</example>

<example framework="nsh">
use puniyu_design::{switch, Size};

{
    let value = signal(%%enabled%%);
    switch("%%rust:switch.autosave%%")
        .checked(value)
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>
