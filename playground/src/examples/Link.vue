<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'link.title', group: 'group.basics', order: 12, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed } from 'vue'
import { PLink } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const controls = { href: ['https://github.com/puniyu', 'https://vuejs.org/'], external: false, disabled: false }
const presets = computed(() => [
  { label: demo('link.openInThisTab'), values: { text: 'Puniyu' } },
  { label: demo('link.openInNewWindow'), values: { text: 'Vue', href: 'https://vuejs.org/', external: true } },
  { label: demo('link.disabled'), values: { disabled: true } },
] as const)
</script>

<template>
  <Playground :component="PLink" :controls :presets text="Puniyu" />
</template>

<example framework="react">
import { PLink } from '@puniyu/design/react'

export default function Example() {
  return <PLink%%attrs%%>{%%text%%}</PLink>
}
</example>

<example framework="nsh">
use puniyu_design::{link, styles::color};

link(%%text%%, %%nsh:href%%)
    .external(%%nsh:external%%)
    .disabled(%%disabled%%)
    .on_navigate(|href, external| println!("{href} {external}"))
</example>

<example framework="flutter">
PLink(
  href: %%dart:href%%,
  external: %%external%%,
  disabled: %%disabled%%,
  onNavigate: (href, external) => debugPrint('$href $external'),
  child: const Text(%%text%%),
)
</example>
