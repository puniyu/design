<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '分割线', group: '基础', order: 15, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PDivider } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const orientations = ['horizontal', 'vertical'] as const
const state = ref({ orientation: 'horizontal' as typeof orientations[number] })
const vertical = computed(() => state.value.orientation === 'vertical')
const example = computed(() => vertical.value
  ? '草稿 <PDivider orientation="vertical" /> 已发布'
  : '<div>草稿</div>\n<PDivider />\n<div>已发布</div>',
)
</script>

<template>
  <Playground :variant="vertical ? 'vertical' : 'default'"
    v-model:values="state" :example :controls="{ orientation: orientations }">
    <template #default>
      <div v-if="vertical">草稿 <PDivider orientation="vertical" /> 已发布</div>
      <div v-else style="width: 100%">
        <div>草稿</div>
        <PDivider />
        <div>已发布</div>
      </div>
    </template>
    <template #presets>
      <button class="tool" type="button" @click="state.orientation = 'horizontal'">水平分割</button>
      <button class="tool" type="button" @click="state.orientation = 'vertical'">垂直分割</button>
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
