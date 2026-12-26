<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '时间选择器', group: '表单', order: 76 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PButton, PTimePicker } from '@puniyu/design/vue'

const value = ref('09:30')
</script>

<template>
  <div class="field">
    <label for="time">{{ demo('预约时间（09:00–18:00）') }}</label>
    <PTimePicker id="time" v-model="value" min="09:00" max="18:00" :step="900" />
    <div class="row">
      <output for="time">{{ value || demo('未选择') }}</output>
      <PButton variant="secondary" @click="value = ''">{{ demo('清空') }}</PButton>
    </div>
  </div>
</template>

<example framework="nsh">
use puniyu_design::{button, time_picker, Variant};
{
    let value = signal("09:30".to_string());
    view().w_full().max_w(px(320.)).gap(px(8.))
        .child(text("预约时间（09:00–18:00）"))
        .child(time_picker(value).label("预约时间（09:00–18:00）").min("09:00").max("18:00").step(900))
        .child(view().flex_row().gap(px(8.)).items_center()
            .child(text(move || if value.get().is_empty() { "未选择".to_string() } else { value.get() }))
            .child(button("清空").variant(Variant::Secondary).on_press(move || value.set(String::new()))))
}
</example>

<example framework="react">
import { useState } from 'react'
import { PButton, PTimePicker } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState('09:30')
  return <div className="field">
    <label htmlFor="time">预约时间（09:00–18:00）</label>
    <PTimePicker id="time" min="09:00" max="18:00" step={900} value={value}
      onChange={event => setValue(event.currentTarget.value)} />
    <div className="row">
      <output htmlFor="time">{value || '未选择'}</output>
      <PButton variant="secondary" onClick={() => setValue('')}>清空</PButton>
    </div>
  </div>
}
</example>

<example framework="flutter">
String value = '09:30';
// ---
Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 8,
  children: [
    PTimePicker(
      label: '预约时间（09:00–18:00）',
      value: value,
      min: '09:00',
      max: '18:00',
      step: 900,
      onChanged: (next) => setState(() => value = next),
    ),
    Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(value.isEmpty ? '未选择' : value),
        PButton(
          variant: PButtonVariant.secondary,
          onPressed: () => setState(() => value = ''),
          child: const Text('清空'),
        ),
      ],
    ),
  ],
)
</example>
