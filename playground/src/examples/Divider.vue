<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'divider.title', group: 'group.basics', order: 15, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PDivider } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const orientations = ['horizontal', 'vertical'] as const
const state = ref({ orientation: 'horizontal' as typeof orientations[number] })
const vertical = computed(() => state.value.orientation === 'vertical')
const example = computed(() => vertical.value
  ? `${escapeMarkup(demo('divider.drafts'))} <PDivider orientation="vertical" /> ${escapeMarkup(demo('divider.published'))}`
  : `<div>${escapeMarkup(demo('divider.drafts'))}</div>\n<PDivider />\n<div>${escapeMarkup(demo('divider.published'))}</div>`,
)
</script>

<template>
  <Playground :variant="vertical ? 'vertical' : 'default'"
    v-model:values="state" :example :controls="{ orientation: orientations }">
    <template #default>
      <div v-if="vertical">{{ demo('divider.drafts') }} <PDivider orientation="vertical" /> {{ demo('divider.published') }}</div>
      <div v-else style="width: 100%">
        <div>{{ demo('divider.drafts') }}</div>
        <PDivider />
        <div>{{ demo('divider.published') }}</div>
      </div>
    </template>
    <template #presets>
      <button class="tool" type="button" @click="state.orientation = 'horizontal'">{{ demo('divider.horizontalDivider') }}</button>
      <button class="tool" type="button" @click="state.orientation = 'vertical'">{{ demo('divider.verticalDivider') }}</button>
    </template>
  </Playground>
</template>

<example framework="react">
import { PDivider } from '@puniyu/design/react'

export default function Example() {
  return (
    <div style={{ width: '100%' }}>
      <div>%%markup:divider.drafts%%</div>
      <PDivider />
      <div>%%markup:divider.published%%</div>
    </div>
  )
}
</example>

<example framework="react" variant="vertical">
import { PDivider } from '@puniyu/design/react'

export default function Example() {
  return <div>%%markup:divider.drafts%% <PDivider orientation="vertical" /> %%markup:divider.published%%</div>
}
</example>

<example framework="nsh">
use puniyu_design::{divider};

view().w_full().child(text("%%rust:divider.drafts%%")).child(divider()).child(text("%%rust:divider.published%%"))
</example>

<example framework="nsh" variant="vertical">
use puniyu_design::{DividerOrientation, divider};

view().flex_row().items_center().gap(px(4.0))
    .child(text("%%rust:divider.drafts%%"))
    .child(divider().orientation(DividerOrientation::Vertical))
    .child(text("%%rust:divider.published%%"))
</example>

<example framework="flutter">
Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: const [Text('%%dart:divider.drafts%%'), PDivider(), Text('%%dart:divider.published%%')],
)
</example>

<example framework="flutter" variant="vertical">
Wrap(
  spacing: 4,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: const [Text('%%dart:divider.drafts%%'), PDivider(orientation: Axis.vertical), Text('%%dart:divider.published%%')],
)
</example>
