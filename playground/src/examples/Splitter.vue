<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'splitter.title', group: 'group.layout', order: 210, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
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
  { get label() { return demo('splitter.equalColumns') }, values: { value: 50 } },
  { get label() { return demo('splitter.narrowSidebar') }, values: { value: 25 } },
  { get label() { return demo('splitter.stackedPanels') }, values: { axis: 'vertical', value: 35 } },
] as const
const label = computed(() => values.value.axis === 'vertical' ? demo('splitter.adjustSidebarHeight') : demo('splitter.adjustSidebarWidth'))
const tokens = computed(() => ({ value: String(values.value.value), axis: values.value.axis, label: label.value }))
const setupCode = computed(() => `import { ref } from 'vue'

const value = ref(${values.value.value})`)
const example = computed(() => `<PSplitter v-model="value" axis="${values.value.axis}" :min="20" :max="80" label="${escapeMarkup(label.value)}">
  <template #first>${escapeMarkup(demo('splitter.contents'))} {{ value }}%</template>
  <template #second>${escapeMarkup(demo('splitter.body'))} {{ 100 - value }}%</template>
</PSplitter>`)
</script>

<template>
  <Playground v-model:values="values" :controls :presets :example :setup-code="setupCode" :tokens>
    <PSplitter v-model="values.value" :axis="values.axis" :min="20" :max="80" :label>
      <template #first>{{ demo('splitter.contents') }} {{ values.value }}%</template>
      <template #second>{{ demo('splitter.body') }} {{ 100 - values.value }}%</template>
    </PSplitter>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PSplitter } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState(%%value%%)
  return <PSplitter value={value} onValueChange={setValue} min={20} max={80} axis="%%axis%%" label="%%markup:label%%"
    first={<>%%markup:splitter.contents%% {value}%</>} second={<>%%markup:splitter.body%% {100 - value}%</>} />
}
</example>

<example framework="flutter">
double value = %%dart:value%%;
// ---
PSplitter(
  value: value,
  onValueChange: (next) => setState(() => value = next),
  axis: Axis.%%enum:axis%%,
  label: '%%dartText:label%%',
  min: 20,
  max: 80,
  first: Text('%%dart:splitter.contents%% ${value.round()}%'),
  second: Text('%%dart:splitter.body%% ${100 - value.round()}%'),
)
</example>

<example framework="nsh">
use puniyu_design::{SplitAxis, splitter};

{
    let value = signal(%%nsh:value%%);
    splitter(value,
        text(move || format!("%%format:splitter.contents%% {}%", value.get())),
        text(move || format!("%%format:splitter.body%% {}%", 100 - value.get())),
    ).axis(SplitAxis::%%case:axis%%).min(20).max(80).label("%%rust:label%%")
}
</example>
