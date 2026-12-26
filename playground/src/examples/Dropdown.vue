<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'dropdown.title', group: 'group.overlays', order: 180 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PDropdown } from '@puniyu/design/vue'

const items = [
  { get label() { return demo('dropdown.copy') }, value: 'copy' },
  { get label() { return demo('dropdown.move') }, value: 'move', disabled: true },
  { get label() { return demo('dropdown.archive') }, value: 'archive' },
]
const selected = ref('')
</script>

<template>
  <PDropdown :items @select="selected = $event">{{ demo('dropdown.moreActions') }}</PDropdown>
  <span role="status">{{ items.find(item => item.value === selected)?.label }}</span>
</template>

<example framework="react">
import { useState } from 'react'
import { PDropdown } from '@puniyu/design/react'

export default function Example() {
  const [selected, setSelected] = useState('')
  const items = [
    { label: '%%js:dropdown.copy%%', value: 'copy' },
    { label: '%%js:dropdown.move%%', value: 'move', disabled: true },
    { label: '%%js:dropdown.archive%%', value: 'archive' },
  ]
  return <>
    <PDropdown items={items} onSelect={setSelected}>%%markup:dropdown.moreActions%%</PDropdown>
    <span role="status">{items.find(item => item.value === selected)?.label}</span>
  </>
}
</example>

<example framework="flutter">
String selected = '';
static const items = [
  PDropdownItem(label: '%%dart:dropdown.copy%%', value: 'copy'),
  PDropdownItem(label: '%%dart:dropdown.move%%', value: 'move', disabled: true),
  PDropdownItem(label: '%%dart:dropdown.archive%%', value: 'archive'),
];
// ---
Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
  PDropdown(items: items, onSelect: (value) => setState(() => selected = value), child: const Text('%%dart:dropdown.moreActions%%')),
  Semantics(liveRegion: true, child: Text(selected.isEmpty ? '' : items.firstWhere((item) => item.value == selected).label)),
])
</example>

<example framework="nsh">
use puniyu_design::{DropdownItem, dropdown};

{
    let selected = signal(String::new());
    view().flex_row().items_center().gap(px(8.0))
        .child(dropdown("%%rust:dropdown.moreActions%%", [
            DropdownItem::new("%%rust:dropdown.copy%%", "copy"),
            DropdownItem::new("%%rust:dropdown.move%%", "move").disabled(true),
            DropdownItem::new("%%rust:dropdown.archive%%", "archive"),
        ]).on_select(move |value| selected.set(value)))
        .child(text(move || match selected.get().as_str() {
            "copy" => "%%rust:dropdown.copy%%", "archive" => "%%rust:dropdown.archive%%", _ => "",
        }).role(AccessibilityRole::Status))
}
</example>
