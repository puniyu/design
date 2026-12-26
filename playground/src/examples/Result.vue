<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '结果', group: '反馈', order: 155, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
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
  danger: { get title() { return demo('保存失败') }, get message() { return demo('草稿已在本地保留，请重试。') } },
  success: { get title() { return demo('保存成功') }, get message() { return demo('草稿已同步。') } },
  warning: { get title() { return demo('同步中断') }, get message() { return demo('请检查网络后重试。') } },
  info: { get title() { return demo('等待保存') }, get message() { return demo('草稿尚未同步。') } },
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
      {{ status === 'success' ? '${demo('模拟失败')}' : status === 'info' ? '${demo('保存')}' : '${demo('重试')}' }}
    </PButton>
  </template>
</PResult>`)
</script>

<template>
  <Playground v-model:values="values" :controls :presets :example :tokens :setup-code="setupCode" :imports="['PButton', 'PResult']">
    <PResult :status="values.status" :title="current.title" :message="values.showMessage ? current.message : undefined">
      <template #actions>
        <PButton @click="values.status = saved ? 'danger' : 'success'">{{ saved ? demo('模拟失败') : values.status === 'info' ? demo('保存') : demo('重试') }}</PButton>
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
      {status === 'success' ? '模拟失败' : status === 'info' ? '保存' : '重试'}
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
            FeedbackStatus::Danger => ("保存失败", "草稿已在本地保留，请重试。", "重试"),
            FeedbackStatus::Success => ("保存成功", "草稿已同步。", "模拟失败"),
            FeedbackStatus::Warning => ("同步中断", "请检查网络后重试。", "重试"),
            FeedbackStatus::Info => ("等待保存", "草稿尚未同步。", "保存"),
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
  PFeedbackStatus.danger: ('保存失败', '草稿已在本地保留，请重试。', '重试'),
  PFeedbackStatus.success: ('保存成功', '草稿已同步。', '模拟失败'),
  PFeedbackStatus.warning: ('同步中断', '请检查网络后重试。', '重试'),
  PFeedbackStatus.info: ('等待保存', '草稿尚未同步。', '保存'),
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
