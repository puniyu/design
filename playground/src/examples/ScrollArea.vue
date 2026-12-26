<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'scrollArea.title', group: 'group.layout', order: 200, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PScrollArea } from '@puniyu/design/vue'
import { definePlayground } from '@/components/Playground/definePlayground'
import Playground from '@/components/Playground/index.vue'

const { controls, values } = definePlayground({
  axis: ['vertical', 'horizontal', 'both'],
  maxHeight: { default: 144, min: 96, max: 320 },
})
const presets = [
  { get label() { return demo('scrollArea.verticalContents') }, values: { axis: 'vertical' } },
  { get label() { return demo('scrollArea.horizontalContents') }, values: { axis: 'horizontal' } },
  { get label() { return demo('scrollArea.scrollBothWays') }, values: { axis: 'both', maxHeight: 200 } },
] as const
const revision = ref(0)
const layout = computed(() => ({
  vertical: '',
  horizontal: 'display: flex; gap: 24px; width: max-content',
  both: 'min-width: 1200px',
})[values.value.axis])
const tokens = computed(() => ({
  layout: {
    vertical: '',
    horizontal: " style={{ display: 'flex', gap: 24, width: 'max-content' }}",
    both: ' style={{ minWidth: 1200 }}',
  }[values.value.axis],
}))
const example = computed(() => `<PScrollArea label="${escapeMarkup(demo('scrollArea.tableOfContents'))}" axis="${values.value.axis}" :max-height="${values.value.maxHeight}">
  <div${layout.value ? ` style="${layout.value}"` : ''}>
    <p v-for="chapter in 20" :key="chapter">${demo('scrollArea.chapter').split('{number}').map(escapeMarkup).join('{{ chapter }}')}</p>
  </div>
</PScrollArea>`)
</script>

<template>
  <Playground v-model:values="values" :controls :presets :example :tokens @reset="revision++">
    <PScrollArea :key="`${revision}-${values.axis}`" :label="demo('scrollArea.tableOfContents')" v-bind="values">
      <div :style="layout">
        <p v-for="chapter in 20" :key="chapter">{{ demo('scrollArea.chapter').replace('{number}', String(chapter)) }}</p>
      </div>
    </PScrollArea>
  </Playground>
</template>

<example framework="react">
import { PScrollArea } from '@puniyu/design/react'

export default function Example() {
  return <PScrollArea label="%%markup:scrollArea.tableOfContents%%"%%attrs%%>
    <div%%layout%%>
      {Array.from({ length: 20 }, (_, i) => <p key={i}>%%markup:scrollArea.chapter|{i + 1}%%</p>)}
    </div>
  </PScrollArea>
}
</example>

<example framework="flutter">
final axis = PScrollAxis.%%enum:axis%%;
final chapters = [
  for (var i = 1; i <= 20; i++)
    Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('%%dart:scrollArea.chapter|$i%%')),
];
// ---
PScrollArea(
  axis: axis,
  label: '%%dart:scrollArea.tableOfContents%%',
  maxHeight: %%dart:maxHeight%%,
  child: axis == PScrollAxis.horizontal
      ? Row(spacing: 24, children: chapters)
      : SizedBox(
          width: axis == PScrollAxis.both ? 1200 : null,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: chapters),
        ),
)
</example>

<example framework="nsh">
use puniyu_design::{ScrollAxis, scroll_area};

{
    let axis = ScrollAxis::%%case:axis%%;
    let chapters = match axis {
        ScrollAxis::Horizontal => view().flex_row().gap(px(24.0)),
        ScrollAxis::Both => view().min_w(px(1200.0)),
        ScrollAxis::Vertical => view(),
    }.children((1..=20).map(|i| text(format!("%%format:scrollArea.chapter|{i}%%")).py(px(8.0))));
    scroll_area(chapters).label("%%rust:scrollArea.tableOfContents%%").axis(axis).max_height(%%nsh:maxHeight%% as f32)
}
</example>
