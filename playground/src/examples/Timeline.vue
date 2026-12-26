<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'timeline.title', group: 'group.display', order: 118, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { vueLiteral } from '@/i18n/example'
import { demo } from '@/locale'
import { computed } from 'vue'
import { PButton, PTimeline } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ events: ['timeline.articlePublication', 'timeline.orderDelivery'], showTime: true, reverse: false })
const presets: { label: string, values: Partial<typeof values.value> }[] = [
  { get label() { return demo('timeline.publicationTimeline') }, values: {} },
  { get label() { return demo('timeline.deliveryProgress') }, values: { events: 'timeline.orderDelivery', reverse: true } },
  { get label() { return demo('timeline.hideTimes') }, values: { showTime: false } },
]

const events = {
  'timeline.articlePublication': [{ time: '09:20', get label() { return demo('timeline.submitFirstDraft') } }, { time: '10:30', get label() { return demo('timeline.completeReview') } }, { time: '11:00', get label() { return demo('timeline.publishArticle') } }],
  'timeline.orderDelivery': [{ time: '08:15', get label() { return demo('timeline.leftWarehouse') } }, { time: '12:30', get label() { return demo('timeline.arrivedAtDeliveryStation') } }, { time: '14:10', get label() { return demo('timeline.outForDelivery') } }, { time: '15:25', get label() { return demo('timeline.delivered') } }],
}
const items = computed(() => {
  const entries = events[values.value.events]
  return values.value.showTime ? entries : entries.map(({ label }) => ({ label }))
})

const eventsIds = { 'timeline.articlePublication': 'publication', 'timeline.orderDelivery': 'delivery' }
const tokens = computed(() => ({
  eventsId: JSON.stringify(eventsIds[values.value.events]),
  reverse: String(values.value.reverse),
  items: JSON.stringify(items.value),
}))
const setupCode = computed(() => `import { ref } from 'vue'

const items = ${tokens.value.items}
const reverse = ref(${tokens.value.reverse})`)
const example = computed(() => `<PTimeline :items="reverse ? [...items].reverse() : items" />
<PButton @click="reverse = !reverse">{{ reverse ? ${vueLiteral(demo('timeline.oldestFirst'))} : ${vueLiteral(demo('timeline.newestFirst'))} }}</PButton>`)
</script>

<template>
  <Playground v-model:values="values" :controls :presets :tokens :example :setup-code="setupCode" :imports="['PButton', 'PTimeline']">
    <PTimeline :items="values.reverse ? [...items].reverse() : items" />
    <PButton @click="values.reverse = !values.reverse">{{ values.reverse ? demo('timeline.oldestFirst') : demo('timeline.newestFirst') }}</PButton>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PTimeline } from '@puniyu/design/react'

const items = %%items%%

export default function Example() {
  const [reverse, setReverse] = useState(%%reverse%%)
  return <>
    <PTimeline items={reverse ? [...items].reverse() : items} />
    <PButton onClick={() => setReverse(!reverse)}>{reverse ? '%%js:timeline.oldestFirst%%' : '%%js:timeline.newestFirst%%'}</PButton>
  </>
}
</example>

<example framework="nsh">
use puniyu_design::{button, timeline};

{
    let events: &[(&str, &str)] = match %%eventsId%% {
        "delivery" => &[("08:15", "%%rust:timeline.leftWarehouse%%"), ("12:30", "%%rust:timeline.arrivedAtDeliveryStation%%"), ("14:10", "%%rust:timeline.outForDelivery%%"), ("15:25", "%%rust:timeline.delivered%%")],
        _ => &[("09:20", "%%rust:timeline.submitFirstDraft%%"), ("10:30", "%%rust:timeline.completeReview%%"), ("11:00", "%%rust:timeline.publishArticle%%")],
    };
    let reverse = signal(%%nsh:reverse%%);
    dynamic(move || {
        let mut rows = timeline();
        let mut entries = events.to_vec();
        if reverse.get() {
            entries.reverse();
        }
        for (time, label) in entries {
            rows = rows.item(%%nsh:showTime%%.then_some(time), text(label));
        }
        view().gap(px(12.0)).child(rows)
            .child(button(if reverse.get() { "%%rust:timeline.oldestFirst%%" } else { "%%rust:timeline.newestFirst%%" })
                .on_press(move || reverse.set(!reverse.get())))
    })
}
</example>

<example framework="flutter">
bool reverse = %%dart:reverse%%;
final items = [
  for (final item in %%dart:items%%)
    PTimelineItem(label: item['label']!, time: item['time']),
];
// ---
Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: [
    PTimeline(items: reverse ? items.reversed.toList() : items),
    PButton(
      onPressed: () => setState(() => reverse = !reverse),
      child: Text(reverse ? '%%dart:timeline.oldestFirst%%' : '%%dart:timeline.newestFirst%%'),
    ),
  ],
)
</example>
