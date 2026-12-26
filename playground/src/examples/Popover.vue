<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'popover.title', group: 'group.overlays', order: 170 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { PButton, PPopover } from '@puniyu/design/vue'
</script>

<template>
  <PPopover>
    <template #trigger>{{ demo('popover.viewPermissions') }}</template>
    <template #default="{ close }">
      <p>{{ demo('popover.permissions') }}</p>
      <PButton size="sm" @click="close">{{ demo('popover.gotIt') }}</PButton>
    </template>
  </PPopover>
</template>

<example framework="react">
import { PButton, PPopover } from '@puniyu/design/react'

export default function Example() {
  return <PPopover trigger="%%markup:popover.viewPermissions%%">
    {close => <>
      <p>%%markup:popover.permissions%%</p>
      <PButton size="sm" onClick={close}>%%markup:popover.gotIt%%</PButton>
    </>}
  </PPopover>
}
</example>

<example framework="flutter">
PPopover(
  builder: (close) => Column(mainAxisSize: MainAxisSize.min, spacing: 12, children: [
    const Text('%%dart:popover.permissions%%'),
    PButton(size: PSize.sm, onPressed: close, child: const Text('%%dart:popover.gotIt%%')),
  ]),
  child: const Text('%%dart:popover.viewPermissions%%'),
)
</example>

<example framework="nsh">
use puniyu_design::{Size, button, popover};

popover("%%rust:popover.viewPermissions%%", |close| {
    view().gap(px(12.0)).items_start()
        .child(text("%%rust:popover.permissions%%"))
        .child(button("%%rust:popover.gotIt%%").size(Size::Sm).on_press(move || close.close()))
})
</example>
