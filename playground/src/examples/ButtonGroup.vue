<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: 'buttonGroup.title', group: 'group.basics', order: 16, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PButtonGroup } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const presets = ['buttonGroup.emptyList', 'buttonGroup.undoAvailable', 'buttonGroup.disabled'] as const
const count = ref(0)
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  count.value = preset === 'buttonGroup.emptyList' ? 0 : 3
  values.value = { size: 'md', disabled: preset === 'buttonGroup.disabled' }
}

const tokens = computed(() => ({
  count: String(count.value),
  attrs: formAttrs(values.value),
  flutterUndo: values.value.disabled ? 'true' : 'count == 0',
  undo: values.value.disabled ? '' : ' disabled={count === 0}',
}))

const setupCode = computed(() => `import { ref } from 'vue'

const count = ref(${count.value})`)

const example = computed(() => `<PButtonGroup aria-label="${escapeMarkup(demo('buttonGroup.editingActions'))}">
  <PButton variant="secondary"${tokens.value.attrs} @click="count++">${escapeMarkup(demo('buttonGroup.add'))}</PButton>
  <PButton variant="secondary"${tokens.value.attrs}${values.value.disabled ? '' : ' :disabled="count === 0"'} @click="count--">${escapeMarkup(demo('buttonGroup.undo'))}</PButton>
</PButtonGroup>
<span>${escapeMarkup(demo('buttonGroup.total'))} {{ count }} ${escapeMarkup(demo('buttonGroup.items'))}</span>`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :imports="['PButtonGroup', 'PButton']" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <PButtonGroup :aria-label="demo('buttonGroup.editingActions')">
        <PButton variant="secondary" v-bind="values" @click="count++">{{ demo('buttonGroup.add') }}</PButton>
        <PButton variant="secondary" :size="values.size" :disabled="values.disabled || count === 0" @click="count--">{{ demo('buttonGroup.undo') }}</PButton>
      </PButtonGroup>
      <span>{{ demo('buttonGroup.total') }} {{ count }} {{ demo('buttonGroup.items') }}</span>
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ demo(preset) }}</PButton>
    </template>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PButtonGroup } from '@puniyu/design/react'

export default function Example() {
  const [count, setCount] = useState(%%count%%)
  return <>
    <PButtonGroup aria-label="%%markup:buttonGroup.editingActions%%">
      <PButton variant="secondary"%%attrs%% onClick={() => setCount(count + 1)}>%%markup:buttonGroup.add%%</PButton>
      <PButton variant="secondary"%%attrs%%%%undo%% onClick={() => setCount(count - 1)}>%%markup:buttonGroup.undo%%</PButton>
    </PButtonGroup>
    <span>%%markup:buttonGroup.total%% {count} %%markup:buttonGroup.items%%</span>
  </>
}
</example>

<example framework="nsh">
use puniyu_design::{Size, Variant, button, button_group};

{
    let count = signal(%%count%%);
    let disabled = %%nsh:disabled%%;
    let size = Size::%%nshSize%%;
    view().gap(px(12.0))
        .child(button_group("%%rust:buttonGroup.editingActions%%", [
            button("%%rust:buttonGroup.add%%").variant(Variant::Secondary).size(size).disabled(disabled)
                .on_press(move || count.set(count.get() + 1)),
            button("%%rust:buttonGroup.undo%%").variant(Variant::Secondary).size(size)
                .disabled(move || disabled || count.get() == 0)
                .on_press(move || count.set(count.get() - 1)),
        ]))
        .child(text(move || format!("%%format:buttonGroup.total%% {} %%format:buttonGroup.items%%", count.get())))
}
</example>

<example framework="flutter">
int count = %%dart:count%%;
// ---
Wrap(
  spacing: 12,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: [
    PButtonGroup(label: '%%dart:buttonGroup.editingActions%%', children: [
      PButton(
        size: PSize.%%enum:size%%,
        variant: PButtonVariant.secondary,
        disabled: %%dart:disabled%%,
        onPressed: () => setState(() => count++),
        child: const Text('%%dart:buttonGroup.add%%'),
      ),
      PButton(
        size: PSize.%%enum:size%%,
        variant: PButtonVariant.secondary,
        disabled: %%flutterUndo%%,
        onPressed: () => setState(() => count--),
        child: const Text('%%dart:buttonGroup.undo%%'),
      ),
    ]),
    Text('%%dart:buttonGroup.total%% $count %%dart:buttonGroup.items%%'),
  ],
)
</example>
