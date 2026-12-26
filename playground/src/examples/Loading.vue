<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '加载遮罩', group: '反馈', order: 131, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PLoading, PButton } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const labels = ['正在保存', '正在提交']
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
  { get label() { return demo('保存中') }, values: { active: true, label: controls.value.label[0] } },
  { get label() { return demo('可操作') }, values: { active: false } },
] as const)
const clicks = ref(0)
const example = computed(() => `<PLoading :active="${values.value.active}" label="${values.value.label}">
  <PButton @click="clicks++">${demo('保存')} {{ clicks }} ${demo('次')}</PButton>
</PLoading>`)
const setupCode = "import { ref } from 'vue'\nconst clicks = ref(0)"
</script>

<template>
  <Playground :controls :presets v-model:values="values" :example :setup-code :imports="['PLoading', 'PButton']" @reset="clicks = 0">
    <PLoading :active="values.active" :label="values.label"><PButton @click="clicks++">{{ demo('保存') }} {{ clicks }} {{ demo('次') }}</PButton></PLoading>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PLoading } from '@puniyu/design/react'

export default function Example() {
  const [clicks, setClicks] = useState(0)
  return <PLoading%%attrs%%>
    <PButton onClick={() => setClicks(clicks + 1)}>保存 {clicks} 次</PButton>
  </PLoading>
}
</example>

<example framework="nsh">
use puniyu_design::{button, loading, styles::color};

{
    let clicks = signal(0);
    loading(dynamic(move || button(format!("保存 {} 次", clicks.get()))
        .on_press(move || clicks.set(clicks.get() + 1))))
        .active(%%nsh:active%%).label(%%nsh:label%%)
}
</example>

<example framework="flutter">
int clicks = 0;
// ---
PLoading(active: %%active%%, label: %%dart:label%%,
  child: PButton(onPressed: () => setState(() => clicks++), child: Text('保存 $clicks 次')))
</example>
