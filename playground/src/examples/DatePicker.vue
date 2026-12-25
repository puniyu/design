<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '日期选择器', group: '表单', order: 75 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { ref } from 'vue'
import { PButton, PDatePicker } from '@puniyu/design/vue'

const value = ref('2026-04-12')
</script>

<template>
  <div class="field">
    <label for="date">出发日期</label>
    <PDatePicker id="date" v-model="value" min="2026-01-01" max="2026-12-31" />
    <div class="row">
      <output for="date">{{ value || '未选择' }}</output>
      <PButton variant="secondary" @click="value = ''">清空</PButton>
    </div>
  </div>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PDatePicker } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState('2026-04-12')
  return <div className="field">
    <label htmlFor="date">出发日期</label>
    <PDatePicker id="date" min="2026-01-01" max="2026-12-31" value={value}
      onChange={event => setValue(event.currentTarget.value)} />
    <div className="row">
      <output htmlFor="date">{value || '未选择'}</output>
      <PButton variant="secondary" onClick={() => setValue('')}>清空</PButton>
    </div>
  </div>
}
</example>
