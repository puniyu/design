<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '时间线', group: '展示', order: 118, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed } from 'vue'
import { PButton, PTimeline } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ events: ['文章发布', '订单配送'], showTime: true, reverse: false })
const presets: { label: string, values: Partial<typeof values.value> }[] = [
  { get label() { return demo('发布时间线') }, values: {} },
  { get label() { return demo('配送进度') }, values: { events: '订单配送', reverse: true } },
  { get label() { return demo('省略时间') }, values: { showTime: false } },
]

const events = {
  文章发布: [{ time: '09:20', get label() { return demo('提交初稿') } }, { time: '10:30', get label() { return demo('完成审核') } }, { time: '11:00', get label() { return demo('发布文章') } }],
  订单配送: [{ time: '08:15', get label() { return demo('仓库出库') } }, { time: '12:30', get label() { return demo('到达配送站') } }, { time: '14:10', get label() { return demo('正在派送') } }, { time: '15:25', get label() { return demo('已签收') } }],
}
const items = computed(() => {
  const entries = events[values.value.events]
  return values.value.showTime ? entries : entries.map(({ label }) => ({ label }))
})

const eventsIds = { 文章发布: 'publication', 订单配送: 'delivery' }
const tokens = computed(() => ({
  eventsId: JSON.stringify(eventsIds[values.value.events]),
  reverse: String(values.value.reverse),
  items: JSON.stringify(items.value),
}))
const setupCode = computed(() => `import { ref } from 'vue'

const items = ${tokens.value.items}
const reverse = ref(${tokens.value.reverse})`)
const example = computed(() => `<PTimeline :items="reverse ? [...items].reverse() : items" />
<PButton @click="reverse = !reverse">{{ reverse ? '${demo('最早优先')}' : '${demo('最新优先')}' }}</PButton>`)
</script>

<template>
  <Playground v-model:values="values" :controls :presets :tokens :example :setup-code="setupCode" :imports="['PButton', 'PTimeline']">
    <PTimeline :items="values.reverse ? [...items].reverse() : items" />
    <PButton @click="values.reverse = !values.reverse">{{ values.reverse ? demo('最早优先') : demo('最新优先') }}</PButton>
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
    <PButton onClick={() => setReverse(!reverse)}>{reverse ? '最早优先' : '最新优先'}</PButton>
  </>
}
</example>

<example framework="nsh">
use puniyu_design::{button, timeline};

{
    let events: &[(&str, &str)] = match %%eventsId%% {
        "delivery" => &[("08:15", "仓库出库"), ("12:30", "到达配送站"), ("14:10", "正在派送"), ("15:25", "已签收")],
        _ => &[("09:20", "提交初稿"), ("10:30", "完成审核"), ("11:00", "发布文章")],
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
            .child(button(if reverse.get() { "最早优先" } else { "最新优先" })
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
      child: Text(reverse ? '最早优先' : '最新优先'),
    ),
  ],
)
</example>
