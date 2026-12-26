<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '气泡卡片', group: '浮层', order: 170 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { PButton, PPopover } from '@puniyu/design/vue'
</script>

<template>
  <PPopover>
    <template #trigger>{{ demo('查看权限') }}</template>
    <template #default="{ close }">
      <p>{{ demo('团队成员可以查看和编辑这篇文章。') }}</p>
      <PButton size="sm" @click="close">{{ demo('知道了') }}</PButton>
    </template>
  </PPopover>
</template>

<example framework="react">
import { PButton, PPopover } from '@puniyu/design/react'

export default function Example() {
  return <PPopover trigger="查看权限">
    {close => <>
      <p>团队成员可以查看和编辑这篇文章。</p>
      <PButton size="sm" onClick={close}>知道了</PButton>
    </>}
  </PPopover>
}
</example>

<example framework="flutter">
PPopover(
  builder: (close) => Column(mainAxisSize: MainAxisSize.min, spacing: 12, children: [
    const Text('团队成员可以查看和编辑这篇文章。'),
    PButton(size: PSize.sm, onPressed: close, child: const Text('知道了')),
  ]),
  child: const Text('查看权限'),
)
</example>

<example framework="nsh">
use puniyu_design::{Size, button, popover};

popover("查看权限", |close| {
    view().gap(px(12.0)).items_start()
        .child(text("团队成员可以查看和编辑这篇文章。"))
        .child(button("知道了").size(Size::Sm).on_press(move || close.close()))
})
</example>
