<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'contextMenu.title', group: 'group.overlays', order: 181, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PContextMenu } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ disabled: false, moveDisabled: true })
const presets = [
  { get label() { return demo('contextMenu.readOnly') }, values: { disabled: false, moveDisabled: true } },
  { get label() { return demo('contextMenu.movable') }, values: { disabled: false, moveDisabled: false } },
  { get label() { return demo('contextMenu.disabled') }, values: { disabled: true } },
] as const
const selected = ref('')
const items = computed(() => [
  { label: demo('contextMenu.copy'), value: 'contextMenu.copy' },
  { label: demo('contextMenu.move'), value: 'contextMenu.move', disabled: values.value.moveDisabled },
  { label: demo('contextMenu.view'), value: 'contextMenu.view' },
])
const tokens = computed(() => ({ off: String(values.value.disabled), lock: String(values.value.moveDisabled) }))
const setupCode = computed(() => `import { ref } from 'vue'
const selected = ref('')
const items = ${JSON.stringify(items.value.map(item => ({ ...item, value: item.label })), null, 2)}`)
const example = computed(() => `<PContextMenu :disabled="${values.value.disabled}" :items="items" @select="selected = $event">
  ${escapeMarkup(demo('contextMenu.triggerHint'))}
</PContextMenu>
<output>{{ selected }}</output>`)
</script>

<template>
  <Playground :controls :presets v-model:values="values" :tokens :example :setup-code @reset="selected = ''">
    <PContextMenu :disabled="values.disabled" :items @select="selected = $event">{{ demo('contextMenu.triggerHint') }}</PContextMenu>
    <output>{{ demo(selected) }}</output>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PContextMenu } from '@puniyu/design/react'

export default function Example() {
  const [selected, setSelected] = useState('')
  const items = [
    { label: '%%js:contextMenu.copy%%', value: '%%js:contextMenu.copy%%' },
    { label: '%%js:contextMenu.move%%', value: '%%js:contextMenu.move%%', disabled: %%lock%% },
    { label: '%%js:contextMenu.view%%', value: '%%js:contextMenu.view%%' },
  ]
  return <>
    <PContextMenu items={items} disabled={%%off%%} onSelect={setSelected}>%%markup:contextMenu.triggerHint%%</PContextMenu>
    <output>{selected}</output>
  </>
}
</example>

<example framework="nsh">
use puniyu_design::{context_menu, ContextMenuItem, styles::color};

{
    let selected = signal(String::new());
    view().child(context_menu("%%rust:contextMenu.triggerHint%%", [
        ContextMenuItem::new("%%rust:contextMenu.copy%%", "%%rust:contextMenu.copy%%"),
        ContextMenuItem::new("%%rust:contextMenu.move%%", "%%rust:contextMenu.move%%").disabled(%%lock%%),
        ContextMenuItem::new("%%rust:contextMenu.view%%", "%%rust:contextMenu.view%%"),
    ]).disabled(%%off%%).on_select(move |value| selected.set(value)))
    .child(text(move || selected.get()).role(AccessibilityRole::Status))
}
</example>

<example framework="flutter">
String selected = '';
// ---
Wrap(spacing: 8, children: [
  PContextMenu(disabled: %%off%%, items: const [
    PContextMenuItem(label: '%%dart:contextMenu.copy%%', value: '%%dart:contextMenu.copy%%'),
    PContextMenuItem(label: '%%dart:contextMenu.move%%', value: '%%dart:contextMenu.move%%', disabled: %%lock%%),
    PContextMenuItem(label: '%%dart:contextMenu.view%%', value: '%%dart:contextMenu.view%%'),
  ], onSelect: (value) => setState(() => selected = value), child: const Text('%%dart:contextMenu.triggerHint%%')),
  Semantics(liveRegion: true, child: Text(selected)),
])
</example>
