<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'tabs.title', group: 'group.navigation', order: 190 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo, demoId } from '@/locale'
import { ref } from 'vue'
import { PTabs } from '@puniyu/design/vue'

const active = ref('drafts')
const items = [
  { get label() { return demo('tabs.drafts') }, value: 'drafts' },
  { get label() { return demo('tabs.pendingReview') }, value: 'review', disabled: true },
  { get label() { return demo('tabs.published') }, value: 'published' },
]
const drafts = [demoId('tabs.springWalkingRoutes'), demoId('tabs.weekendReadingNotes')]
const published = [demoId('tabs.mountainTravelDiary')]
</script>

<template>
  <PTabs v-model="active" :items :label="demo('tabs.articleStatus')">
    <template #default="{ item }">
      <ul>
        <li v-for="title in item.value === 'drafts' ? drafts : published" :key="title">{{ demo(title) }}</li>
      </ul>
    </template>
  </PTabs>
</template>

<example framework="react">
import { useState } from 'react'
import { PTabs } from '@puniyu/design/react'

export default function Example() {
  const [active, setActive] = useState('drafts')
  const items = [
    { label: '%%js:tabs.drafts%%', value: 'drafts' },
    { label: '%%js:tabs.pendingReview%%', value: 'review', disabled: true },
    { label: '%%js:tabs.published%%', value: 'published' },
  ]
  const drafts = ['%%js:tabs.springWalkingRoutes%%', '%%js:tabs.weekendReadingNotes%%']
  const published = ['%%js:tabs.mountainTravelDiary%%']
  return (
    <PTabs items={items} label="%%markup:tabs.articleStatus%%" value={active} onValueChange={setActive}
      renderPanel={item => <ul>
        {(item.value === 'drafts' ? drafts : published).map(title => <li key={title}>{title}</li>)}
      </ul>} />
  )
}
</example>

<example framework="nsh">
use puniyu_design::{NavigationItem, tabs};

{
    let active = signal("drafts");
    tabs(active, [
        NavigationItem::new("drafts", "%%rust:tabs.drafts%%"),
        NavigationItem::new("review", "%%rust:tabs.pendingReview%%").disabled(true),
        NavigationItem::new("published", "%%rust:tabs.published%%"),
    ]).label("%%rust:tabs.articleStatus%%").panel(|item| {
        if item == "drafts" {
            view().child(text("%%rust:tabs.springWalkingRoutes%%")).child(text("%%rust:tabs.weekendReadingNotes%%"))
        } else {
            view().child(text("%%rust:tabs.mountainTravelDiary%%"))
        }
    })
}
</example>

<example framework="flutter">
String active = 'drafts';
// ---
PTabs<String>(
  value: active,
  label: '%%dart:tabs.articleStatus%%',
  items: const [
    PNavigationItem(label: '%%dart:tabs.drafts%%', value: 'drafts'),
    PNavigationItem(label: '%%dart:tabs.pendingReview%%', value: 'review', disabled: true),
    PNavigationItem(label: '%%dart:tabs.published%%', value: 'published'),
  ],
  onChanged: (value) => setState(() => active = value),
  panelBuilder: (item) => item.value == 'drafts'
      ? const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('%%dart:tabs.springWalkingRoutes%%'), Text('%%dart:tabs.weekendReadingNotes%%'),
        ])
      : const Text('%%dart:tabs.mountainTravelDiary%%'),
)
</example>
