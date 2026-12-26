<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '滑块', group: '表单', order: 74 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PButton, PSlider } from '@puniyu/design/vue'

const value = ref(50)
</script>

<template>
  <div class="field">
    <label for="range">{{ demo('音量（每次调整 5%）') }}</label>
    <PSlider id="range" v-model="value" :min="0" :max="100" :step="5" />
    <div class="row">
      <output for="range">{{ `${value}%` }}</output>
      <PButton variant="secondary" @click="value = 50">{{ demo('重置') }}</PButton>
    </div>
  </div>
</template>

<example framework="flutter">
double volume = 50;
// ---
SizedBox(width: 320, child: Column(mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
    PFormItem(name: 'range', label: '音量（每次调整 5%）',
      child: PSlider(value: volume, min: 0, max: 100, step: 5,
        onChanged: (next) => setState(() => volume = next))),
    Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
      Text('${volume.round()}%'),
      PButton(variant: PButtonVariant.secondary,
        onPressed: () => setState(() => volume = 50), child: const Text('重置')),
    ]),
  ]))
</example>

<example framework="nsh">
use puniyu_design::{button, slider, Variant};
{
    let value = signal(50.0);
    view().w_full().max_w(px(320.)).gap(px(8.))
        .child(text("音量（每次调整 5%）"))
        .child(slider(value).label("音量（每次调整 5%）").min(0.).max(100.).step(5.))
        .child(view().flex_row().gap(px(8.)).items_center()
            .child(text(move || format!("{}%", value.get())))
            .child(button("重置").variant(Variant::Secondary).on_press(move || value.set(50.0))))
}
</example>

<example framework="react">
import { useState } from 'react'
import { PButton, PSlider } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState(50)
  return <div className="field">
    <label htmlFor="range">音量（每次调整 5%）</label>
    <PSlider id="range" min={0} max={100} step={5} value={value}
      onValueChange={setValue} />
    <div className="row">
      <output htmlFor="range">{`${value}%`}</output>
      <PButton variant="secondary" onClick={() => setValue(50)}>重置</PButton>
    </div>
  </div>
}
</example>
