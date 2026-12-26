<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '分割线', group: '基础', order: 15, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PDivider } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const orientations = ['horizontal', 'vertical'] as const
const state = ref({ orientation: 'horizontal' as typeof orientations[number] })
const vertical = computed(() => state.value.orientation === 'vertical')
const example = computed(() => vertical.value
  ? demo('草稿 <PDivider orientation="vertical" /> 已发布')
  : demo('<div>草稿</div>\n<PDivider />\n<div>已发布</div>'),
)
</script>

<template>
  <Playground :variant="vertical ? 'vertical' : 'default'"
    v-model:values="state" :example :controls="{ orientation: orientations }">
    <template #default>
      <div v-if="vertical">{{ demo('草稿') }} <PDivider orientation="vertical" /> {{ demo('已发布') }}</div>
      <div v-else style="width: 100%">
        <div>{{ demo('草稿') }}</div>
        <PDivider />
        <div>{{ demo('已发布') }}</div>
      </div>
    </template>
    <template #presets>
      <button class="tool" type="button" @click="state.orientation = 'horizontal'">{{ demo('水平分割') }}</button>
      <button class="tool" type="button" @click="state.orientation = 'vertical'">{{ demo('垂直分割') }}</button>
    </template>
  </Playground>
</template>

<example framework="react">
import { PDivider } from '@puniyu/design/react'

export default function Example() {
  return (
    <div style={{ width: '100%' }}>
      <div>草稿</div>
      <PDivider />
      <div>已发布</div>
    </div>
  )
}
</example>

<example framework="react" variant="vertical">
import { PDivider } from '@puniyu/design/react'

export default function Example() {
  return <div>草稿 <PDivider orientation="vertical" /> 已发布</div>
}
</example>

<example framework="nsh">
use puniyu_design::{divider};

view().w_full().child(text("草稿")).child(divider()).child(text("已发布"))
</example>

<example framework="nsh" variant="vertical">
use puniyu_design::{DividerOrientation, divider};

view().flex_row().items_center().gap(px(4.0))
    .child(text("草稿"))
    .child(divider().orientation(DividerOrientation::Vertical))
    .child(text("已发布"))
</example>

<example framework="flutter">
Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: const [Text('草稿'), PDivider(), Text('已发布')],
)
</example>

<example framework="flutter" variant="vertical">
Wrap(
  spacing: 4,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: const [Text('草稿'), PDivider(orientation: Axis.vertical), Text('已发布')],
)
</example>
