<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'list.title', group: 'group.display', order: 121, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { vueLiteral } from '@/i18n/example'
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed } from 'vue'
import { PButton, PList } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ tasks: ['list.proofreading', 'list.meetingPrep', 'list.travelChecklist'], empty: false })
const presets: { label: string, values: Partial<typeof values.value> }[] = [
  { get label() { return demo('list.proofreadingTasks') }, values: {} },
  { get label() { return demo('list.meetingPrep') }, values: { tasks: 'list.meetingPrep' } },
  { get label() { return demo('list.travelChecklist') }, values: { tasks: 'list.travelChecklist' } },
  { get label() { return demo('list.allDone') }, values: { empty: true } },
]

const tasks = {
  'list.proofreading': ['list.proofreadTitle', 'list.checkLinks'],
  'list.meetingPrep': ['list.bookMeetingRoom', 'list.sendAgenda', 'list.checkProjector'],
  'list.travelChecklist': ['list.confirmTrainNumber', 'list.bringID', 'list.packLuggage', 'list.bookARide'],
}
const items = computed(() => tasks[values.value.tasks].map(label => ({ label: demo(label) })))

const tasksIds = { 'list.proofreading': 'proofreading', 'list.meetingPrep': 'meeting', 'list.travelChecklist': 'travel' }
const tokens = computed(() => ({
  tasksId: JSON.stringify(tasksIds[values.value.tasks]),
  empty: String(values.value.empty),
  items: JSON.stringify(items.value),
}))
const setupCode = computed(() => `import { ref } from 'vue'

const items = ${tokens.value.items}
const empty = ref(${tokens.value.empty})`)
const example = computed(() => `<PList :items="empty ? [] : items">
  <template #empty>${escapeMarkup(demo('list.allTasksCompleted'))}</template>
</PList>
<PButton @click="empty = !empty">{{ empty ? ${vueLiteral(demo('list.restoreTasks'))} : ${vueLiteral(demo('list.allDone'))} }}</PButton>`)
</script>

<template>
  <Playground v-model:values="values" :controls :presets :tokens :example :setup-code="setupCode" :imports="['PButton', 'PList']">
    <PList :items="values.empty ? [] : items">
      <template #empty>{{ demo('list.allTasksCompleted') }}</template>
    </PList>
    <PButton @click="values.empty = !values.empty">{{ values.empty ? demo('list.restoreTasks') : demo('list.allDone') }}</PButton>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PList } from '@puniyu/design/react'

const items = %%items%%

export default function Example() {
  const [empty, setEmpty] = useState(%%empty%%)
  return <>
    <PList items={empty ? [] : items} empty="%%markup:list.allTasksCompleted%%" />
    <PButton onClick={() => setEmpty(!empty)}>{empty ? '%%js:list.restoreTasks%%' : '%%js:list.allDone%%'}</PButton>
  </>
}
</example>

<example framework="nsh">
use puniyu_design::{button, list};

{
    let tasks: &[&str] = match %%tasksId%% {
        "meeting" => &["%%rust:list.bookMeetingRoom%%", "%%rust:list.sendAgenda%%", "%%rust:list.checkProjector%%"],
        "travel" => &["%%rust:list.confirmTrainNumber%%", "%%rust:list.bringID%%", "%%rust:list.packLuggage%%", "%%rust:list.bookARide%%"],
        _ => &["%%rust:list.proofreadTitle%%", "%%rust:list.checkLinks%%"],
    };
    let done = signal(%%nsh:empty%%);
    dynamic(move || {
        let mut rows = list().empty(text("%%rust:list.allTasksCompleted%%"));
        if !done.get() {
            for &task in tasks {
                rows = rows.item(text(task));
            }
        }
        view().gap(px(12.0)).child(rows)
            .child(button(if done.get() { "%%rust:list.restoreTasks%%" } else { "%%rust:list.allDone%%" })
                .on_press(move || done.set(!done.get())))
    })
}
</example>

<example framework="flutter">
bool empty = %%dart:empty%%;
final items = [
  for (final item in %%dart:items%%)
    PListItem(label: item['label']!),
];
// ---
Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: [
    PList<PListItem>(items: empty ? [] : items, empty: const Text('%%dart:list.allTasksCompleted%%')),
    PButton(
      onPressed: () => setState(() => empty = !empty),
      child: Text(empty ? '%%dart:list.restoreTasks%%' : '%%dart:list.allDone%%'),
    ),
  ],
)
</example>
