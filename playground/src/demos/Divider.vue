<script lang="ts">
import type { DemoMeta } from '@/components/Demo/defineDemo'

export const meta = { title: '分割线', group: '基础', order: 15, custom: true } satisfies DemoMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PDivider } from '@puniyu/design'
import DemoPanel from '@/components/Demo/index.vue'

const orientations = ['horizontal', 'vertical'] as const
const state = ref({ orientation: 'horizontal' as typeof orientations[number] })
const vertical = computed(() => state.value.orientation === 'vertical')
const example = computed(() => vertical.value
  ? '草稿 <PDivider orientation="vertical" /> 已发布'
  : '<div>草稿</div>\n<PDivider />\n<div>已发布</div>',
)
</script>

<template>
  <DemoPanel v-model:values="state" :example :controls="{ orientation: orientations }">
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
  </DemoPanel>
</template>
