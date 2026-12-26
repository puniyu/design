<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'result.title', group: 'group.feedback', order: 155, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { vueLiteral } from '@/i18n/example'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PResult } from '@puniyu/design/vue'

import { definePlayground } from '@/components/Playground/definePlayground'
import Playground from '@/components/Playground/index.vue'

const { controls, values } = definePlayground({
  status: ['danger', 'success', 'warning', 'info'],
  showMessage: true,
})
const states = {
  danger: { get title() { return demo('result.saveFailed') }, get message() { return demo('result.localDraftNotice') } },
  success: { get title() { return demo('result.saved') }, get message() { return demo('result.draftSynced') } },
  warning: { get title() { return demo('result.syncInterrupted') }, get message() { return demo('result.retryHint') } },
  info: { get title() { return demo('result.waitingToSave') }, get message() { return demo('result.draftHasNotSyncedYet') } },
}
const presets = computed(() => Object.entries(states).map(([status, { title }]) => ({ label: title, values: { status } })))
const saved = computed(() => values.value.status === 'success')
const current = computed(() => states[values.value.status])
const stateCode = computed(() => `const states = {
${Object.entries(states).map(([key, { title, message }]) =>
  `  ${key}: { title: '${title}'${values.value.showMessage ? `, message: '${message}'` : ''} },`,
).join('\n')}
}`)
const tokens = computed(() => ({
  states: stateCode.value,
  status: values.value.status,
  flutterMessage: values.value.showMessage ? 'states[status]!.$2' : 'null',
}))
const setupCode = computed(() => `import { ref } from 'vue'

${stateCode.value}
const status = ref<keyof typeof states>('${values.value.status}')`)
const example = computed(() => `<PResult :status="status" v-bind="states[status]">
  <template #actions>
    <PButton @click="status = status === 'success' ? 'danger' : 'success'">
      {{ status === 'success' ? ${vueLiteral(demo('result.simulateFailure'))} : status === 'info' ? ${vueLiteral(demo('result.save'))} : ${vueLiteral(demo('result.retry'))} }}
    </PButton>
  </template>
</PResult>`)
</script>

<template>
  <Playground v-model:values="values" :controls :presets :example :tokens :setup-code="setupCode" :imports="['PButton', 'PResult']">
    <PResult :status="values.status" :title="current.title" :message="values.showMessage ? current.message : undefined">
      <template #actions>
        <PButton @click="values.status = saved ? 'danger' : 'success'">{{ saved ? demo('result.simulateFailure') : values.status === 'info' ? demo('result.save') : demo('result.retry') }}</PButton>
      </template>
    </PResult>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PResult } from '@puniyu/design/react'

%%states%%

export default function Example() {
  const [status, setStatus] = useState<keyof typeof states>('%%status%%')
  return <PResult status={status} {...states[status]} actions={
    <PButton onClick={() => setStatus(status === 'success' ? 'danger' : 'success')}>
      {status === 'success' ? '%%js:result.simulateFailure%%' : status === 'info' ? '%%js:result.save%%' : '%%js:result.retry%%'}
    </PButton>
  } />
}
</example>

<example framework="nsh">
use puniyu_design::{FeedbackStatus, button, result};

{
    let status = signal(FeedbackStatus::%%case:status%%);
    dynamic(move || {
        let (title, message, action) = match status.get() {
            FeedbackStatus::Danger => ("%%rust:result.saveFailed%%", "%%rust:result.localDraftNotice%%", "%%rust:result.retry%%"),
            FeedbackStatus::Success => ("%%rust:result.saved%%", "%%rust:result.draftSynced%%", "%%rust:result.simulateFailure%%"),
            FeedbackStatus::Warning => ("%%rust:result.syncInterrupted%%", "%%rust:result.retryHint%%", "%%rust:result.retry%%"),
            FeedbackStatus::Info => ("%%rust:result.waitingToSave%%", "%%rust:result.draftHasNotSyncedYet%%", "%%rust:result.save%%"),
        };
        let mut panel = result(title).status(status.get());
        if %%nsh:showMessage%% {
            panel = panel.message(message);
        }
        panel.action(button(action).on_press(move || {
            status.set(if status.get() == FeedbackStatus::Success {
                FeedbackStatus::Danger
            } else {
                FeedbackStatus::Success
            });
        }))
    })
}
</example>

<example framework="flutter">
var status = PFeedbackStatus.%%enum:status%%;
final states = {
  PFeedbackStatus.danger: ('%%dart:result.saveFailed%%', '%%dart:result.localDraftNotice%%', '%%dart:result.retry%%'),
  PFeedbackStatus.success: ('%%dart:result.saved%%', '%%dart:result.draftSynced%%', '%%dart:result.simulateFailure%%'),
  PFeedbackStatus.warning: ('%%dart:result.syncInterrupted%%', '%%dart:result.retryHint%%', '%%dart:result.retry%%'),
  PFeedbackStatus.info: ('%%dart:result.waitingToSave%%', '%%dart:result.draftHasNotSyncedYet%%', '%%dart:result.save%%'),
};
// ---
PResult(
  status: status,
  title: states[status]!.$1,
  message: %%flutterMessage%%,
  actions: [
    PButton(
      onPressed: () => setState(() {
        status = status == PFeedbackStatus.success
            ? PFeedbackStatus.danger
            : PFeedbackStatus.success;
      }),
      child: Text(states[status]!.$3),
    ),
  ],
)
</example>
