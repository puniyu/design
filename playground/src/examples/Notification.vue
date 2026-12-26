<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'notification.title', group: 'group.feedback', order: 154, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { useDemoDefault } from '@/i18n/demo'
import { vueLiteral } from '@/i18n/example'
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PNotification } from '@puniyu/design/vue'

import { attributes, definePlayground } from '@/components/Playground/definePlayground'
import Playground from '@/components/Playground/index.vue'

const { controls, values } = definePlayground({
  title: demo('notification.newComment') as string,
  duration: { options: [0, 3000, 6000, 10000], default: 6000 },
})
const resetTitle = useDemoDefault(values, 'title', () => demo('notification.newComment'))
const presets = [
  { label: 'notification.quickAlert', duration: 3000 },
  { label: 'notification.standardNotification', duration: 6000 },
  { label: 'notification.dismissManually', duration: 0 },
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
const example = computed(() => `<PButton @click="count++; read = false">${escapeMarkup(demo('notification.showNotification'))}</PButton>
<PNotification v-if="count" :key="count"${attributes(values.value)}>
  ${escapeMarkup(demo('notification.comment'))}
  <template #action>
    <PButton variant="secondary" @click="read = true">{{ read ? ${vueLiteral(demo('notification.read'))} : ${vueLiteral(demo('notification.markAsRead'))} }}</PButton>
  </template>
</PNotification>`)
</script>

<template>
  <Playground v-model:values="values" :controls :example :setup-code="setupCode" :imports="['PButton', 'PNotification']" @reset="clear">
    <template #default>
      <PButton @click="show()">{{ demo('notification.showNotification') }}</PButton>
      <PNotification v-if="count" :key="count" v-bind="values">
        {{ demo('notification.comment') }}
        <template #action>
          <PButton variant="secondary" @click="read = true">{{ read ? demo('notification.read') : demo('notification.markAsRead') }}</PButton>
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
    <PButton onClick={() => { setCount(count + 1); setRead(false) }}>%%markup:notification.showNotification%%</PButton>
    {count > 0 && <PNotification key={count}%%attrs%% action={
      <PButton variant="secondary" onClick={() => setRead(true)}>{read ? '%%js:notification.read%%' : '%%js:notification.markAsRead%%'}</PButton>
    }>%%markup:notification.comment%%</PNotification>}
  </>
}
</example>

<example framework="flutter">
int count = 0;
bool read = false;
// ---
Wrap(spacing: 12, runSpacing: 12, children: [
  PButton(onPressed: () => setState(() { count++; read = false; }), child: const Text('%%dart:notification.showNotification%%')),
  if (count > 0)
    PNotification(key: ValueKey(count), title: %%dart:title%%, duration: Duration(milliseconds: %%dart:duration%%),
      action: PButton(variant: PButtonVariant.secondary, onPressed: () => setState(() => read = true), child: Text(read ? '%%dart:notification.read%%' : '%%dart:notification.markAsRead%%')),
      child: const Text('%%dart:notification.comment%%')),
])
</example>

<example framework="nsh">
use puniyu_design::{Variant, button, notification};

{
    let count = signal(0);
    view().gap(px(12.0)).items_center()
        .child(button("%%rust:notification.showNotification%%").on_press(move || count.update(|n| *n += 1)))
        .child(dynamic(move || (count.get() > 0).then(|| {
            let read = signal(false);
            notification(%%nsh:title%%, "%%rust:notification.comment%%")
                .duration(%%nsh:duration%%)
                .action(move || dynamic(move || {
                    button(if read.get() { "%%rust:notification.read%%" } else { "%%rust:notification.markAsRead%%" })
                        .variant(Variant::Secondary)
                        .on_press(move || read.set(true))
                }))
        })))
}
</example>
