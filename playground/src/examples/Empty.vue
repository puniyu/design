<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'empty.title', group: 'group.display', order: 110, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PEmpty, PButton } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { escapeMarkup } from '@/components/Playground/definePlayground'

const presets = [
  { get message() { return demo('empty.noProjectsMatchYourFilters') }, get action() { return demo('empty.clearFilters') }, get result() { return demo('empty.allProjectsDesignSystem') } },
  { get message() { return demo('empty.noProjectsYet') }, get action() { return demo('empty.createProject') }, get result() { return demo('empty.untitledProject') } },
  { get message() { return demo('empty.noNewNotifications') }, action: '', result: '' },
] as const
const state = ref<typeof presets[number]>(presets[0])
const custom = ref<string>()
const text = computed({
  get: () => custom.value ?? state.value.message,
  set: (value: string) => { custom.value = value },
})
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
  custom.value = undefined
  done.value = false
}

const tokens = computed(() => ({
  message: JSON.stringify(message.value),
  action: state.value.action,
  result: state.value.result,
}))
</script>

<template>
  <Playground :tokens="tokens" :values="{ ...state, message }" :variant="state.action ? 'action' : 'default'"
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
          <option v-for="(item, index) in presets" :key="index" :value="item.action">{{ item.action || demo('empty.none') }}</option>
        </select>
      </label>
    </template>
    <template #presets>
      <button v-for="(item, index) in presets" :key="index" class="tool" type="button" @click="reset(item)">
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
