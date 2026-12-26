<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'menu.title', group: 'group.navigation', order: 193 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo, demoId } from '@/locale'
import { ref } from 'vue'
import { PMenu } from '@puniyu/design/vue'

const page = ref(demoId('menu.drafts'))
const items = [
  { get label() { return demo('menu.overview') }, value: demoId('menu.overview') },
  { get label() { return demo('menu.articles') }, value: demoId('menu.articles'), children: [
    { get label() { return demo('menu.drafts') }, value: demoId('menu.drafts') },
    { get label() { return demo('menu.published') }, value: demoId('menu.published') },
  ] },
  { get label() { return demo('menu.teamSettings') }, value: demoId('menu.teamSettings'), disabled: true },
]
</script>

<template>
  <PMenu v-model="page" :items :label="demo('menu.workspace')" />
  <span aria-live="polite">{{ demo('menu.currentPage') }} {{ demo(page) }}</span>
</template>

<example framework="react">
import { useState } from 'react'
import { PMenu } from '@puniyu/design/react'

export default function Example() {
  const [page, setPage] = useState('%%js:menu.drafts%%')
  return (
    <>
      <PMenu value={page} onValueChange={setPage} label="%%markup:menu.workspace%%" items={[
        { label: '%%js:menu.overview%%', value: '%%js:menu.overview%%' },
        { label: '%%js:menu.articles%%', value: '%%js:menu.articles%%', children: [
          { label: '%%js:menu.drafts%%', value: '%%js:menu.drafts%%' },
          { label: '%%js:menu.published%%', value: '%%js:menu.published%%' },
        ] },
        { label: '%%js:menu.teamSettings%%', value: '%%js:menu.teamSettings%%', disabled: true },
      ]} />
      <span aria-live="polite">%%markup:menu.currentPage%%{page}</span>
    </>
  )
}
</example>

<example framework="nsh">
use puniyu_design::{TreeNode, menu};

{
    let page = signal("%%rust:menu.drafts%%");
    view().gap(px(12.0))
        .child(menu(page, [
            TreeNode::new("%%rust:menu.overview%%", "%%rust:menu.overview%%"),
            TreeNode::new("%%rust:menu.articles%%", "%%rust:menu.articles%%").children([
                TreeNode::new("%%rust:menu.drafts%%", "%%rust:menu.drafts%%"), TreeNode::new("%%rust:menu.published%%", "%%rust:menu.published%%"),
            ]),
            TreeNode::new("%%rust:menu.teamSettings%%", "%%rust:menu.teamSettings%%").disabled(true),
        ]).label("%%rust:menu.workspace%%"))
        .child(view().role(AccessibilityRole::Status).child(text(move || format!("%%format:menu.currentPage%%{}", page.get()))))
}
</example>

<example framework="flutter">
String page = '%%dart:menu.drafts%%';
// ---
Column(mainAxisSize: MainAxisSize.min, children: [
  PMenu<String>(
    label: '%%dart:menu.workspace%%',
    value: page,
    onChanged: (value) => setState(() => page = value),
    items: const [
      PMenuItem(label: '%%dart:menu.overview%%', value: '%%dart:menu.overview%%'),
      PMenuItem(label: '%%dart:menu.articles%%', value: '%%dart:menu.articles%%', children: [
        PMenuItem(label: '%%dart:menu.drafts%%', value: '%%dart:menu.drafts%%'),
        PMenuItem(label: '%%dart:menu.published%%', value: '%%dart:menu.published%%'),
      ]),
      PMenuItem(label: '%%dart:menu.teamSettings%%', value: '%%dart:menu.teamSettings%%', disabled: true),
    ],
  ),
  Semantics(liveRegion: true, child: Text('%%dart:menu.currentPage%%$page')),
])
</example>
