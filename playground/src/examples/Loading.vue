<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'loading.title', group: 'group.feedback', order: 131, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PLoading, PButton } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const labels = ['loading.saving', 'loading.submitting']
const controls = computed(() => ({ active: true, label: labels.map(demo) }))
const selected = ref(0)
const active = ref(true)
const values = computed({
  get: () => ({ active: active.value, label: controls.value.label[selected.value] }),
  set: value => {
    active.value = value.active
    selected.value = controls.value.label.indexOf(value.label)
  },
})
const presets = computed(() => [
  { get label() { return demo('loading.savingPreset') }, values: { active: true, label: controls.value.label[0] } },
  { get label() { return demo('loading.interactive') }, values: { active: false } },
] as const)
const clicks = ref(0)
const example = computed(() => `<PLoading :active="${values.value.active}" label="${values.value.label}">
  <PButton @click="clicks++">${escapeMarkup(demo('loading.save'))} {{ clicks }} ${escapeMarkup(demo('loading.times'))}</PButton>
</PLoading>`)
const setupCode = "import { ref } from 'vue'\nconst clicks = ref(0)"
</script>

<template>
  <Playground :controls :presets v-model:values="values" :example :setup-code :imports="['PLoading', 'PButton']" @reset="clicks = 0">
    <PLoading :active="values.active" :label="values.label"><PButton @click="clicks++">{{ demo('loading.save') }} {{ clicks }} {{ demo('loading.times') }}</PButton></PLoading>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PLoading } from '@puniyu/design/react'

export default function Example() {
  const [clicks, setClicks] = useState(0)
  return <PLoading%%attrs%%>
    <PButton onClick={() => setClicks(clicks + 1)}>%%markup:loading.save%% {clicks} %%markup:loading.times%%</PButton>
  </PLoading>
}
</example>

<example framework="nsh">
use puniyu_design::{button, loading, styles::color};

{
    let clicks = signal(0);
    loading(dynamic(move || button(format!("%%format:loading.save%% {} %%format:loading.times%%", clicks.get()))
        .on_press(move || clicks.set(clicks.get() + 1))))
        .active(%%nsh:active%%).label(%%nsh:label%%)
}
</example>

<example framework="flutter">
int clicks = 0;
// ---
PLoading(active: %%active%%, label: %%dart:label%%,
  child: PButton(onPressed: () => setState(() => clicks++), child: Text('%%dart:loading.save%% $clicks %%dart:loading.times%%')))
</example>
