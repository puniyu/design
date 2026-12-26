<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '分隔面板', group: '布局', order: 210, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PSplitter } from '@puniyu/design/vue'
import { definePlayground } from '@/components/Playground/definePlayground'
import Playground from '@/components/Playground/index.vue'

const { controls, values } = definePlayground({
  axis: ['horizontal', 'vertical'],
  value: { default: 50, min: 20, max: 80 },
})
const presets = [
  { get label() { return demo('左右均分') }, values: { value: 50 } },
  { get label() { return demo('窄目录') }, values: { value: 25 } },
  { get label() { return demo('上下分栏') }, values: { axis: 'vertical', value: 35 } },
] as const
const label = computed(() => values.value.axis === 'vertical' ? demo('调整目录高度') : demo('调整目录宽度'))
const tokens = computed(() => ({ value: String(values.value.value), axis: values.value.axis, label: label.value }))
const setupCode = computed(() => `import { ref } from 'vue'

const value = ref(${values.value.value})`)
const example = computed(() => `<PSplitter v-model="value" axis="${values.value.axis}" :min="20" :max="80" label="${label.value}">
  <template #first>${demo('目录')} {{ value }}%</template>
  <template #second>${demo('正文')} {{ 100 - value }}%</template>
</PSplitter>`)
</script>

<template>
  <Playground v-model:values="values" :controls :presets :example :setup-code="setupCode" :tokens>
    <PSplitter v-model="values.value" :axis="values.axis" :min="20" :max="80" :label>
      <template #first>{{ demo('目录') }} {{ values.value }}%</template>
      <template #second>{{ demo('正文') }} {{ 100 - values.value }}%</template>
    </PSplitter>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PSplitter } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState(%%value%%)
  return <PSplitter value={value} onValueChange={setValue} min={20} max={80} axis="%%axis%%" label="%%label%%"
    first={<>目录 {value}%</>} second={<>正文 {100 - value}%</>} />
}
</example>

<example framework="flutter">
double value = %%dart:value%%;
// ---
PSplitter(
  value: value,
  onValueChange: (next) => setState(() => value = next),
  axis: Axis.%%enum:axis%%,
  label: '%%label%%',
  min: 20,
  max: 80,
  first: Text('目录 ${value.round()}%'),
  second: Text('正文 ${100 - value.round()}%'),
)
</example>

<example framework="nsh">
use puniyu_design::{SplitAxis, splitter};

{
    let value = signal(%%nsh:value%%);
    splitter(value,
        text(move || format!("目录 {}%", value.get())),
        text(move || format!("正文 {}%", 100 - value.get())),
    ).axis(SplitAxis::%%case:axis%%).min(20).max(80).label("%%label%%")
}
</example>
