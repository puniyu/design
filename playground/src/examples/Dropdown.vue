<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '下拉菜单', group: '浮层', order: 180 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PDropdown } from '@puniyu/design/vue'

const items = [
  { get label() { return demo('复制') }, value: 'copy' },
  { get label() { return demo('移动') }, value: 'move', disabled: true },
  { get label() { return demo('归档') }, value: 'archive' },
]
const selected = ref('')
</script>

<template>
  <PDropdown :items @select="selected = $event">{{ demo('更多操作') }}</PDropdown>
  <span role="status">{{ items.find(item => item.value === selected)?.label }}</span>
</template>

<example framework="react">
import { useState } from 'react'
import { PDropdown } from '@puniyu/design/react'

export default function Example() {
  const [selected, setSelected] = useState('')
  const items = [
    { label: '复制', value: 'copy' },
    { label: '移动', value: 'move', disabled: true },
    { label: '归档', value: 'archive' },
  ]
  return <>
    <PDropdown items={items} onSelect={setSelected}>更多操作</PDropdown>
    <span role="status">{items.find(item => item.value === selected)?.label}</span>
  </>
}
</example>

<example framework="flutter">
String selected = '';
static const items = [
  PDropdownItem(label: '复制', value: 'copy'),
  PDropdownItem(label: '移动', value: 'move', disabled: true),
  PDropdownItem(label: '归档', value: 'archive'),
];
// ---
Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
  PDropdown(items: items, onSelect: (value) => setState(() => selected = value), child: const Text('更多操作')),
  Semantics(liveRegion: true, child: Text(selected.isEmpty ? '' : items.firstWhere((item) => item.value == selected).label)),
])
</example>

<example framework="nsh">
use puniyu_design::{DropdownItem, dropdown};

{
    let selected = signal(String::new());
    view().flex_row().items_center().gap(px(8.0))
        .child(dropdown("更多操作", [
            DropdownItem::new("复制", "copy"),
            DropdownItem::new("移动", "move").disabled(true),
            DropdownItem::new("归档", "archive"),
        ]).on_select(move |value| selected.set(value)))
        .child(text(move || match selected.get().as_str() {
            "copy" => "复制", "archive" => "归档", _ => "",
        }).role(AccessibilityRole::Status))
}
</example>
