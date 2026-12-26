<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'datePicker.title', group: 'group.form', order: 75 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PButton, PDatePicker } from '@puniyu/design/vue'

const value = ref('2026-04-12')
</script>

<template>
  <div class="field">
    <label for="date">{{ demo('datePicker.departureDate') }}</label>
    <PDatePicker id="date" v-model="value" min="2026-01-01" max="2026-12-31" />
    <div class="row">
      <output for="date">{{ value || demo('datePicker.noneSelected') }}</output>
      <PButton variant="secondary" @click="value = ''">{{ demo('datePicker.clear') }}</PButton>
    </div>
  </div>
</template>

<example framework="nsh">
use puniyu_design::{button, date_picker, Variant};
{
    let value = signal("2026-04-12".to_string());
    view().w_full().max_w(px(320.)).gap(px(8.))
        .child(text("%%rust:datePicker.departureDate%%"))
        .child(date_picker(value).label("%%rust:datePicker.departureDate%%").min("2026-01-01").max("2026-12-31"))
        .child(view().flex_row().gap(px(8.)).items_center()
            .child(text(move || if value.get().is_empty() { "%%rust:datePicker.noneSelected%%".to_string() } else { value.get() }))
            .child(button("%%rust:datePicker.clear%%").variant(Variant::Secondary).on_press(move || value.set(String::new()))))
}
</example>

<example framework="react">
import { useState } from 'react'
import { PButton, PDatePicker } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState('2026-04-12')
  return <div className="field">
    <label htmlFor="date">%%markup:datePicker.departureDate%%</label>
    <PDatePicker id="date" min="2026-01-01" max="2026-12-31" value={value}
      onChange={event => setValue(event.currentTarget.value)} />
    <div className="row">
      <output htmlFor="date">{value || '%%js:datePicker.noneSelected%%'}</output>
      <PButton variant="secondary" onClick={() => setValue('')}>%%markup:datePicker.clear%%</PButton>
    </div>
  </div>
}
</example>

<example framework="flutter">
String value = '2026-04-12';
// ---
Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 8,
  children: [
    PDatePicker(
      label: '%%dart:datePicker.departureDate%%',
      value: value,
      min: '2026-01-01',
      max: '2026-12-31',
      onChanged: (next) => setState(() => value = next),
    ),
    Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(value.isEmpty ? '%%dart:datePicker.noneSelected%%' : value),
        PButton(
          variant: PButtonVariant.secondary,
          onPressed: () => setState(() => value = ''),
          child: const Text('%%dart:datePicker.clear%%'),
        ),
      ],
    ),
  ],
)
</example>
