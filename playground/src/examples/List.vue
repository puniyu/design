<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '列表', group: '展示', order: 121, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed } from 'vue'
import { PButton, PList } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ tasks: ['文章校对', '会议准备', '出行清单'], empty: false })
const presets: { label: string, values: Partial<typeof values.value> }[] = [
  { get label() { return demo('校对任务') }, values: {} },
  { get label() { return demo('会议准备') }, values: { tasks: '会议准备' } },
  { get label() { return demo('出行清单') }, values: { tasks: '出行清单' } },
  { get label() { return demo('全部完成') }, values: { empty: true } },
]

const tasks = {
  文章校对: ['校对标题', '检查链接'],
  会议准备: ['预订会议室', '发送议程', '检查投影设备'],
  出行清单: ['确认车次', '携带证件', '整理行李', '预约接送'],
}
const items = computed(() => tasks[values.value.tasks].map(label => ({ label: demo(label) })))

const tasksIds = { 文章校对: 'proofreading', 会议准备: 'meeting', 出行清单: 'travel' }
const tokens = computed(() => ({
  tasksId: JSON.stringify(tasksIds[values.value.tasks]),
  empty: String(values.value.empty),
  items: JSON.stringify(items.value),
}))
const setupCode = computed(() => `import { ref } from 'vue'

const items = ${tokens.value.items}
const empty = ref(${tokens.value.empty})`)
const example = computed(() => `<PList :items="empty ? [] : items">
  <template #empty>${demo('全部任务已完成')}</template>
</PList>
<PButton @click="empty = !empty">{{ empty ? '${demo('恢复任务')}' : '${demo('全部完成')}' }}</PButton>`)
</script>

<template>
  <Playground v-model:values="values" :controls :presets :tokens :example :setup-code="setupCode" :imports="['PButton', 'PList']">
    <PList :items="values.empty ? [] : items">
      <template #empty>{{ demo('全部任务已完成') }}</template>
    </PList>
    <PButton @click="values.empty = !values.empty">{{ values.empty ? demo('恢复任务') : demo('全部完成') }}</PButton>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PList } from '@puniyu/design/react'

const items = %%items%%

export default function Example() {
  const [empty, setEmpty] = useState(%%empty%%)
  return <>
    <PList items={empty ? [] : items} empty="全部任务已完成" />
    <PButton onClick={() => setEmpty(!empty)}>{empty ? '恢复任务' : '全部完成'}</PButton>
  </>
}
</example>

<example framework="nsh">
use puniyu_design::{button, list};

{
    let tasks: &[&str] = match %%tasksId%% {
        "meeting" => &["预订会议室", "发送议程", "检查投影设备"],
        "travel" => &["确认车次", "携带证件", "整理行李", "预约接送"],
        _ => &["校对标题", "检查链接"],
    };
    let done = signal(%%nsh:empty%%);
    dynamic(move || {
        let mut rows = list().empty(text("全部任务已完成"));
        if !done.get() {
            for &task in tasks {
                rows = rows.item(text(task));
            }
        }
        view().gap(px(12.0)).child(rows)
            .child(button(if done.get() { "恢复任务" } else { "全部完成" })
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
    PList<PListItem>(items: empty ? [] : items, empty: const Text('全部任务已完成')),
    PButton(
      onPressed: () => setState(() => empty = !empty),
      child: Text(empty ? '恢复任务' : '全部完成'),
    ),
  ],
)
</example>
