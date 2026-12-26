<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'inputNumber.title', group: 'group.form', order: 73 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PButton, PInputNumber } from '@puniyu/design/vue'

const value = ref<number | null>(3)
</script>

<template>
  <div class="field">
    <label for="number">{{ demo('inputNumber.quantity120Units') }}</label>
    <PInputNumber id="number" v-model="value" :min="1" :max="20" :step="1" />
    <div class="row">
      <output for="number">{{ value === null ? demo('inputNumber.notEntered') : `${value} ${demo('inputNumber.units')}` }}</output>
      <PButton variant="secondary" @click="value = null">{{ demo('inputNumber.clear') }}</PButton>
    </div>
  </div>
</template>

<example framework="flutter">
double? quantity = 3;
// ---
SizedBox(width: 320, child: Column(mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
    PFormItem(name: 'number', label: '%%dart:inputNumber.quantity%%（1–20 %%dart:inputNumber.units%%）',
      child: PInputNumber(value: quantity, min: 1, max: 20, step: 1,
        onChanged: (next) => setState(() => quantity = next))),
    Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
      Text(quantity == null ? '%%dart:inputNumber.notEntered%%' : '${quantity!.toStringAsFixed(0)} %%dart:inputNumber.units%%'),
      PButton(variant: PButtonVariant.secondary,
        onPressed: () => setState(() => quantity = null), child: const Text('%%dart:inputNumber.clear%%')),
    ]),
  ]))
</example>

<example framework="nsh">
use puniyu_design::{button, input_number, Variant};
{
    let value = signal(Some(3.0));
    view().w_full().max_w(px(320.)).gap(px(8.))
        .child(text("%%rust:inputNumber.quantity%%（1–20 %%rust:inputNumber.units%%）"))
        .child(input_number(value).label("%%rust:inputNumber.quantity%%（1–20 %%rust:inputNumber.units%%）").min(1.).max(20.).step(1.))
        .child(view().flex_row().gap(px(8.)).items_center()
            .child(text(move || value.get().map_or_else(|| "%%rust:inputNumber.notEntered%%".to_string(), |n| format!("{n} %%format:inputNumber.units%%"))))
            .child(button("%%rust:inputNumber.clear%%").variant(Variant::Secondary).on_press(move || value.set(None))))
}
</example>

<example framework="react">
import { useState } from 'react'
import { PButton, PInputNumber } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState<number | null>(3)
  return <div className="field">
    <label htmlFor="number">%%markup:inputNumber.quantity%%（1–20 %%markup:inputNumber.units%%）</label>
    <PInputNumber id="number" min={1} max={20} step={1} value={value}
      onValueChange={setValue} />
    <div className="row">
      <output htmlFor="number">{value === null ? '%%js:inputNumber.notEntered%%' : `${value} %%template:inputNumber.units%%`}</output>
      <PButton variant="secondary" onClick={() => setValue(null)}>%%markup:inputNumber.clear%%</PButton>
    </div>
  </div>
}
</example>
