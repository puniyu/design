<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '上下文菜单', group: '浮层', order: 181, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PContextMenu } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ disabled: false, moveDisabled: true })
const presets = [
  { label: '只读', values: { disabled: false, moveDisabled: true } },
  { label: '可移动', values: { disabled: false, moveDisabled: false } },
  { label: '禁用', values: { disabled: true } },
] as const
const selected = ref('')
const items = computed(() => [
  { label: '复制', value: '复制' },
  { label: '移动', value: '移动', disabled: values.value.moveDisabled },
  { label: '查看', value: '查看' },
])
const tokens = computed(() => ({ off: String(values.value.disabled), lock: String(values.value.moveDisabled) }))
const setupCode = computed(() => `import { ref } from 'vue'
const selected = ref('')
const items = ${JSON.stringify(items.value, null, 2)}`)
const example = computed(() => `<PContextMenu :disabled="${values.value.disabled}" :items="items" @select="selected = $event">
  右键或长按此处
</PContextMenu>
<output>{{ selected }}</output>`)
</script>

<template>
  <Playground :controls :presets v-model:values="values" :tokens :example :setup-code @reset="selected = ''">
    <PContextMenu :disabled="values.disabled" :items @select="selected = $event">右键或长按此处</PContextMenu>
    <output>{{ selected }}</output>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PContextMenu } from '@puniyu/design/react'

export default function Example() {
  const [selected, setSelected] = useState('')
  const items = [
    { label: '复制', value: '复制' },
    { label: '移动', value: '移动', disabled: %%lock%% },
    { label: '查看', value: '查看' },
  ]
  return <>
    <PContextMenu items={items} disabled={%%off%%} onSelect={setSelected}>右键或长按此处</PContextMenu>
    <output>{selected}</output>
  </>
}
</example>

<example framework="nsh">
use puniyu_design::{context_menu, ContextMenuItem, styles::color};

{
    let selected = signal(String::new());
    view().child(context_menu("右键或长按此处", [
        ContextMenuItem::new("复制", "复制"),
        ContextMenuItem::new("移动", "移动").disabled(%%lock%%),
        ContextMenuItem::new("查看", "查看"),
    ]).disabled(%%off%%).on_select(move |value| selected.set(value)))
    .child(text(move || selected.get()).role(AccessibilityRole::Status))
}
</example>

<example framework="flutter">
String selected = '';
// ---
Wrap(spacing: 8, children: [
  PContextMenu(disabled: %%off%%, items: const [
    PContextMenuItem(label: '复制', value: '复制'),
    PContextMenuItem(label: '移动', value: '移动', disabled: %%lock%%),
    PContextMenuItem(label: '查看', value: '查看'),
  ], onSelect: (value) => setState(() => selected = value), child: const Text('右键或长按此处')),
  Semantics(liveRegion: true, child: Text(selected)),
])
</example>
