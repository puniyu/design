<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'breadcrumb.title', group: 'group.navigation', order: 192 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PBreadcrumb, PButton } from '@puniyu/design/vue'

const path = [{ get label() { return demo('breadcrumb.workspace') } }, { get label() { return demo('breadcrumb.articles') } }, { get label() { return demo('breadcrumb.springReflections') } }]
const depth = ref(path.length)
</script>

<template>
  <PBreadcrumb :items="path.slice(0, depth)">
    <template #default="{ item, index }">
      <button type="button" @click="depth = index + 1">{{ item.label }}</button>
    </template>
  </PBreadcrumb>
  <PButton v-if="depth < path.length" variant="secondary" @click="depth++">
    {{ demo('breadcrumb.open') }} {{ path[depth]?.label }}
  </PButton>
</template>

<example framework="react">
import { useState } from 'react'
import { PBreadcrumb, PButton } from '@puniyu/design/react'

export default function Example() {
  const path = [{ label: '%%js:breadcrumb.workspace%%' }, { label: '%%js:breadcrumb.articles%%' }, { label: '%%js:breadcrumb.springReflections%%' }]
  const [depth, setDepth] = useState(path.length)
  return (
    <>
      <PBreadcrumb items={path.slice(0, depth)} renderItem={(item, index) => (
        <button type="button" onClick={() => setDepth(index + 1)}>{item.label}</button>
      )} />
      {depth < path.length && <PButton variant="secondary" onClick={() => setDepth(depth + 1)}>%%markup:breadcrumb.open%%{path[depth]?.label}</PButton>}
    </>
  )
}
</example>

<example framework="nsh">
use puniyu_design::{Variant, breadcrumb, button};

{
    let path = ["%%rust:breadcrumb.workspace%%", "%%rust:breadcrumb.articles%%", "%%rust:breadcrumb.springReflections%%"];
    let depth = signal(path.len());
    view().gap(px(12.0))
        .child(breadcrumb(path).depth(depth))
        .child(dynamic(move || path.get(depth.get()).map(|label| {
            button(format!("%%format:breadcrumb.open%%{label}")).variant(Variant::Secondary)
                .on_press(move || depth.set(depth.get() + 1))
        })))
}
</example>

<example framework="flutter">
final path = const [
  PBreadcrumbItem(label: '%%dart:breadcrumb.workspace%%'),
  PBreadcrumbItem(label: '%%dart:breadcrumb.articles%%'),
  PBreadcrumbItem(label: '%%dart:breadcrumb.springReflections%%'),
];
int depth = 3;
// ---
Column(mainAxisSize: MainAxisSize.min, children: [
  PBreadcrumb(
    items: path.take(depth).toList(),
    itemBuilder: (item, index) => PButton(
      variant: PButtonVariant.ghost,
      onPressed: () => setState(() => depth = index + 1),
      child: Text(item.label),
    ),
  ),
  if (depth < path.length)
    PButton(
      variant: PButtonVariant.secondary,
      onPressed: () => setState(() => depth++),
      child: Text('%%dart:breadcrumb.open%%${path[depth].label}'),
    ),
])
</example>
