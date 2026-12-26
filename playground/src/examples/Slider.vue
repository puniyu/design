<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'slider.title', group: 'group.form', order: 74 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PButton, PSlider } from '@puniyu/design/vue'

const value = ref(50)
</script>

<template>
  <div class="field">
    <label for="range">{{ demo('slider.volumeStep5') }}</label>
    <PSlider id="range" v-model="value" :min="0" :max="100" :step="5" />
    <div class="row">
      <output for="range">{{ `${value}%` }}</output>
      <PButton variant="secondary" @click="value = 50">{{ demo('slider.reset') }}</PButton>
    </div>
  </div>
</template>

<example framework="flutter">
double volume = 50;
// ---
SizedBox(width: 320, child: Column(mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
    PFormItem(name: 'range', label: '%%dart:slider.volume%%（%%dart:slider.step%% 5%）',
      child: PSlider(value: volume, min: 0, max: 100, step: 5,
        onChanged: (next) => setState(() => volume = next))),
    Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
      Text('${volume.round()}%'),
      PButton(variant: PButtonVariant.secondary,
        onPressed: () => setState(() => volume = 50), child: const Text('%%dart:slider.reset%%')),
    ]),
  ]))
</example>

<example framework="nsh">
use puniyu_design::{button, slider, Variant};
{
    let value = signal(50.0);
    view().w_full().max_w(px(320.)).gap(px(8.))
        .child(text("%%rust:slider.volume%%（%%rust:slider.step%% 5%）"))
        .child(slider(value).label("%%rust:slider.volume%%（%%rust:slider.step%% 5%）").min(0.).max(100.).step(5.))
        .child(view().flex_row().gap(px(8.)).items_center()
            .child(text(move || format!("{}%", value.get())))
            .child(button("%%rust:slider.reset%%").variant(Variant::Secondary).on_press(move || value.set(50.0))))
}
</example>

<example framework="react">
import { useState } from 'react'
import { PButton, PSlider } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState(50)
  return <div className="field">
    <label htmlFor="range">%%markup:slider.volume%%（%%markup:slider.step%% 5%）</label>
    <PSlider id="range" min={0} max={100} step={5} value={value}
      onValueChange={setValue} />
    <div className="row">
      <output htmlFor="range">{`${value}%`}</output>
      <PButton variant="secondary" onClick={() => setValue(50)}>%%markup:slider.reset%%</PButton>
    </div>
  </div>
}
</example>
