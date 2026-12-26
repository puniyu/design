<script lang="ts">
import type { PlaygroundMeta, Values } from '@/components/Playground/definePlayground'

export const meta = { title: '空状态', group: '展示', order: 110, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PEmpty, PButton } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { escapeMarkup } from '@/components/Playground/definePlayground'

const presets = [
  { message: '没有符合筛选条件的项目', action: '清除筛选', result: '全部项目 · 设计系统' },
  { message: '还没有项目', action: '创建项目', result: '未命名项目' },
  { message: '暂无新通知', action: '', result: '' },
] as const
const state = ref<typeof presets[number]>(presets[0])
const text = ref<string>(state.value.message)
const message = computed(() => text.value.trim() || state.value.message)
const done = ref(false)
const setupCode = "import { ref } from 'vue'\n\nconst done = ref(false)"
const example = computed(() => {
  const attr = `message="${escapeMarkup(message.value)}"`
  const { action, result } = state.value
  if (!action) return `<PEmpty ${attr} />`
  return `<div v-if="done" role="status">${result}</div>
<PEmpty v-else ${attr}>
  <template #action>
    <PButton @click="done = true">${action}</PButton>
  </template>
</PEmpty>`
})

function reset(item: typeof presets[number] = presets[0]) {
  state.value = item
  text.value = item.message
  done.value = false
}

const tokens = computed(() => ({
  message: JSON.stringify(message.value),
  action: state.value.action,
  result: state.value.result,
}))

const share = computed(() => ({
  controls: { action: presets.map(item => item.action), message: '' },
  values: { action: state.value.action, message: text.value },
  restore(saved: Values) {
    const item = presets.find(item => item.action === saved.action)
    if (item) reset(item)
    if (typeof saved.message === 'string') text.value = saved.message
  },
}))
</script>

<template>
  <Playground :share :tokens="tokens" :values="{ ...state, message }" :variant="state.action ? 'action' : 'default'"
    :example="example" :imports="state.action ? ['PEmpty', 'PButton'] : ['PEmpty']" :setup-code="state.action ? setupCode : undefined" @reset="reset()">
    <template #default>
      <div v-if="done" role="status">{{ state.result }}</div>
      <PEmpty v-else :message="message">
        <template v-if="state.action" #action>
          <PButton @click="done = true">{{ state.action }}</PButton>
        </template>
      </PEmpty>
    </template>
    <template #controls>
      <label>message<input v-model="text" type="text" :placeholder="state.message" @input="done = false"></label>
      <label>action
        <select :value="state.action" @change="reset(presets[($event.target as HTMLSelectElement).selectedIndex])">
          <option v-for="item in presets" :key="item.message" :value="item.action">{{ item.action || '无' }}</option>
        </select>
      </label>
    </template>
    <template #presets>
      <button v-for="item in presets" :key="item.message" class="tool" type="button" @click="reset(item)">
        {{ item.message }}
      </button>
    </template>
  </Playground>
</template>

<example framework="react">
import { PEmpty } from '@puniyu/design/react'

export default function Example() {
  return <PEmpty message={%%message%%} />
}
</example>

<example framework="react" variant="action">
import { useState } from 'react'
import { PButton, PEmpty } from '@puniyu/design/react'

export default function Example() {
  const [done, setDone] = useState(false)

  if (done) return <div role="status">%%result%%</div>
  return <PEmpty message={%%message%%} action={<PButton onClick={() => setDone(true)}>%%action%%</PButton>} />
}
</example>

<example framework="nsh">
use puniyu_design::{empty};

empty().message(%%nsh:message%%)
</example>

<example framework="nsh" variant="action">
use puniyu_design::{button, empty};

{
    let done = signal(false);
    dynamic(move || {
        if done.get() {
            text(%%nsh:result%%).role(AccessibilityRole::Status).into_element()
        } else {
            empty().message(%%nsh:message%%)
                .action(button(%%nsh:action%%).on_press(move || done.set(true)))
                .into_element()
        }
    })
}
</example>

<example framework="flutter">
PEmpty(message: %%dart:message%%)
</example>

<example framework="flutter" variant="action">
bool done = false;
// ---
done
    ? Semantics(liveRegion: true, child: Text(%%dart:result%%))
    : PEmpty(
        message: %%dart:message%%,
        action: PButton(
          onPressed: () => setState(() => done = true),
          child: Text(%%dart:action%%),
        ),
      )
</example>
