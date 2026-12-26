<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '面包屑', group: '导航', order: 192 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PBreadcrumb, PButton } from '@puniyu/design/vue'

const path = [{ get label() { return demo('工作区') } }, { get label() { return demo('文章') } }, { get label() { return demo('春日随笔') } }]
const depth = ref(path.length)
</script>

<template>
  <PBreadcrumb :items="path.slice(0, depth)">
    <template #default="{ item, index }">
      <button type="button" @click="depth = index + 1">{{ item.label }}</button>
    </template>
  </PBreadcrumb>
  <PButton v-if="depth < path.length" variant="secondary" @click="depth++">
    {{ demo('打开') }} {{ path[depth]?.label }}
  </PButton>
</template>

<example framework="react">
import { useState } from 'react'
import { PBreadcrumb, PButton } from '@puniyu/design/react'

export default function Example() {
  const path = [{ label: '工作区' }, { label: '文章' }, { label: '春日随笔' }]
  const [depth, setDepth] = useState(path.length)
  return (
    <>
      <PBreadcrumb items={path.slice(0, depth)} renderItem={(item, index) => (
        <button type="button" onClick={() => setDepth(index + 1)}>{item.label}</button>
      )} />
      {depth < path.length && <PButton variant="secondary" onClick={() => setDepth(depth + 1)}>打开{path[depth]?.label}</PButton>}
    </>
  )
}
</example>

<example framework="nsh">
use puniyu_design::{Variant, breadcrumb, button};

{
    let path = ["工作区", "文章", "春日随笔"];
    let depth = signal(path.len());
    view().gap(px(12.0))
        .child(breadcrumb(path).depth(depth))
        .child(dynamic(move || path.get(depth.get()).map(|label| {
            button(format!("打开{label}")).variant(Variant::Secondary)
                .on_press(move || depth.set(depth.get() + 1))
        })))
}
</example>

<example framework="flutter">
final path = const [
  PBreadcrumbItem(label: '工作区'),
  PBreadcrumbItem(label: '文章'),
  PBreadcrumbItem(label: '春日随笔'),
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
      child: Text('打开${path[depth].label}'),
    ),
])
</example>
