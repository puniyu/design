<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '滑块', group: '表单', order: 74 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { ref } from 'vue'
import { PButton, PSlider } from '@puniyu/design/vue'

const value = ref(50)
</script>

<template>
  <div class="field">
    <label for="range">音量</label>
    <PSlider id="range" v-model="value" :min="0" :max="100" :step="5" />
    <div class="row">
      <output for="range">{{ `${value}%` }}</output>
      <PButton variant="secondary" @click="value = 50">重置</PButton>
    </div>
  </div>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PSlider } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState(50)
  return <div className="field">
    <label htmlFor="range">音量</label>
    <PSlider id="range" min={0} max={100} step={5} value={value}
      onValueChange={setValue} />
    <div className="row">
      <output htmlFor="range">{`${value}%`}</output>
      <PButton variant="secondary" onClick={() => setValue(50)}>重置</PButton>
    </div>
  </div>
}
</example>
