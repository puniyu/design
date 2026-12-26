<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '数字输入框', group: '表单', order: 73 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { ref } from 'vue'
import { PButton, PInputNumber } from '@puniyu/design/vue'

const value = ref<number | null>(3)
</script>

<template>
  <div class="field">
    <label for="number">购买数量（1–20 件）</label>
    <PInputNumber id="number" v-model="value" :min="1" :max="20" :step="1" />
    <div class="row">
      <output for="number">{{ value === null ? '未填写' : `${value} 件` }}</output>
      <PButton variant="secondary" @click="value = null">清空</PButton>
    </div>
  </div>
</template>

<example framework="rust">
use puniyu_design::{button, input_number, Variant};
{
    let value = signal(Some(3.0));
    view().w_full().max_w(px(320.)).gap(px(8.))
        .child(text("购买数量（1–20 件）"))
        .child(input_number(value).label("购买数量（1–20 件）").min(1.).max(20.).step(1.))
        .child(view().flex_row().gap(px(8.)).items_center()
            .child(text(move || value.get().map_or_else(|| "未填写".to_string(), |n| format!("{n} 件"))))
            .child(button("清空").variant(Variant::Secondary).on_press(move || value.set(None))))
}
</example>

<example framework="react">
import { useState } from 'react'
import { PButton, PInputNumber } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState<number | null>(3)
  return <div className="field">
    <label htmlFor="number">购买数量（1–20 件）</label>
    <PInputNumber id="number" min={1} max={20} step={1} value={value}
      onValueChange={setValue} />
    <div className="row">
      <output htmlFor="number">{value === null ? '未填写' : `${value} 件`}</output>
      <PButton variant="secondary" onClick={() => setValue(null)}>清空</PButton>
    </div>
  </div>
}
</example>
