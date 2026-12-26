<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '通知', group: '反馈', order: 154, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { useDemoDefault } from '@/i18n/demo'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PNotification } from '@puniyu/design/vue'

import { attributes, definePlayground } from '@/components/Playground/definePlayground'
import Playground from '@/components/Playground/index.vue'

const { controls, values } = definePlayground({
  title: demo('收到新评论') as string,
  duration: { options: [0, 3000, 6000, 10000], default: 6000 },
})
const resetTitle = useDemoDefault(values, 'title', () => demo('收到新评论'))
const presets = [
  { label: '快速提醒', duration: 3000 },
  { label: '常规通知', duration: 6000 },
  { label: '手动关闭', duration: 0 },
] as const
const count = ref(0)
const read = ref(false)

function show(duration = values.value.duration) {
  values.value.duration = duration
  count.value++
  read.value = false
}

function clear() {
  resetTitle()
  count.value = 0
  read.value = false
}

const setupCode = `import { ref } from 'vue'

const count = ref(0)
const read = ref(false)`
const example = computed(() => `<PButton @click="count++; read = false">${demo('显示通知')}</PButton>
<PNotification v-if="count" :key="count"${attributes(values.value)}>
  ${demo('小林评论了你的文章《山间日落》。')}
  <template #action>
    <PButton variant="secondary" @click="read = true">{{ read ? '${demo('已读')}' : '${demo('标为已读')}' }}</PButton>
  </template>
</PNotification>`)
</script>

<template>
  <Playground v-model:values="values" :controls :example :setup-code="setupCode" :imports="['PButton', 'PNotification']" @reset="clear">
    <template #default>
      <PButton @click="show()">{{ demo('显示通知') }}</PButton>
      <PNotification v-if="count" :key="count" v-bind="values">
        {{ demo('小林评论了你的文章《山间日落》。') }}
        <template #action>
          <PButton variant="secondary" @click="read = true">{{ read ? demo('已读') : demo('标为已读') }}</PButton>
        </template>
      </PNotification>
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset.label" variant="secondary" @click="show(preset.duration)">
        {{ demo(preset.label) }}
      </PButton>
    </template>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PNotification } from '@puniyu/design/react'

export default function Example() {
  const [count, setCount] = useState(0)
  const [read, setRead] = useState(false)
  return <>
    <PButton onClick={() => { setCount(count + 1); setRead(false) }}>显示通知</PButton>
    {count > 0 && <PNotification key={count}%%attrs%% action={
      <PButton variant="secondary" onClick={() => setRead(true)}>{read ? '已读' : '标为已读'}</PButton>
    }>小林评论了你的文章《山间日落》。</PNotification>}
  </>
}
</example>

<example framework="flutter">
int count = 0;
bool read = false;
// ---
Wrap(spacing: 12, runSpacing: 12, children: [
  PButton(onPressed: () => setState(() { count++; read = false; }), child: const Text('显示通知')),
  if (count > 0)
    PNotification(key: ValueKey(count), title: %%dart:title%%, duration: Duration(milliseconds: %%dart:duration%%),
      action: PButton(variant: PButtonVariant.secondary, onPressed: () => setState(() => read = true), child: Text(read ? '已读' : '标为已读')),
      child: const Text('小林评论了你的文章《山间日落》。')),
])
</example>

<example framework="nsh">
use puniyu_design::{Variant, button, notification};

{
    let count = signal(0);
    view().gap(px(12.0)).items_center()
        .child(button("显示通知").on_press(move || count.update(|n| *n += 1)))
        .child(dynamic(move || (count.get() > 0).then(|| {
            let read = signal(false);
            notification(%%nsh:title%%, "小林评论了你的文章《山间日落》。")
                .duration(%%nsh:duration%%)
                .action(move || dynamic(move || {
                    button(if read.get() { "已读" } else { "标为已读" })
                        .variant(Variant::Secondary)
                        .on_press(move || read.set(true))
                }))
        })))
}
</example>
