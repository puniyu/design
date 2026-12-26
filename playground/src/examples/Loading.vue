<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '加载遮罩', group: '反馈', order: 131, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PLoading, PButton } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ active: true, label: ['正在保存', '正在提交'] })
const presets = [
  { label: '保存中', values: { active: true, label: '正在保存' } },
  { label: '可操作', values: { active: false } },
] as const
const clicks = ref(0)
const example = computed(() => `<PLoading :active="${values.value.active}" label="${values.value.label}">
  <PButton @click="clicks++">保存 {{ clicks }} 次</PButton>
</PLoading>`)
const setupCode = "import { ref } from 'vue'\nconst clicks = ref(0)"
</script>

<template>
  <Playground :controls :presets v-model:values="values" :example :setup-code :imports="['PLoading', 'PButton']" @reset="clicks = 0">
    <PLoading v-bind="values"><PButton @click="clicks++">保存 {{ clicks }} 次</PButton></PLoading>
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
