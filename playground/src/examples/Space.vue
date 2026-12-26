<script lang="ts">
import { definePlayground, type PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '间距', group: '基础', order: 17, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed } from 'vue'
import { PButton, PSpace } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const { controls, values } = definePlayground({
  direction: ['horizontal', 'vertical'], align: ['center', 'start', 'end'],
  gap: { default: 8, min: 0, max: 32 }, wrap: true,
})
const presets = ['紧凑', '纵向', '换行'] as const
function reset(preset: typeof presets[number] = '紧凑') {
  values.value = {
    direction: preset === '纵向' ? 'vertical' : 'horizontal',
    align: preset === '纵向' ? 'start' : 'center',
    gap: preset === '紧凑' ? 8 : 16, wrap: preset !== '纵向',
  }
}
const tokens = computed(() => ({
  direction: values.value.direction,
  align: values.value.align,
  gap: String(values.value.gap),
  wrap: String(values.value.wrap),
  vertical: String(values.value.direction === 'vertical'),
}))
const example = computed(() => `<PSpace direction="${values.value.direction}" align="${values.value.align}" :gap="${values.value.gap}" :wrap="${values.value.wrap}">
  <span>${demo('设计')}</span><span>${demo('组件库')}</span><span>${demo('开发指南')}</span><span>${demo('更新日志')}</span>
</PSpace>`)
</script>

<template>
  <Playground v-model:values="values" :controls :tokens :example :imports="['PSpace']" @reset="reset()">
    <template #default>
      <PSpace v-bind="values">
        <span>{{ demo('设计') }}</span><span>{{ demo('组件库') }}</span><span>{{ demo('开发指南') }}</span><span>{{ demo('更新日志') }}</span>
      </PSpace>
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ demo(preset) }}</PButton>
    </template>
  </Playground>
</template>

<example framework="react">
import { PSpace } from '@puniyu/design/react'

export default function Example() {
  return <PSpace direction="%%direction%%" align="%%align%%" gap={%%gap%%} wrap={%%wrap%%}>
    <span>设计</span><span>组件库</span><span>开发指南</span><span>更新日志</span>
  </PSpace>
}
</example>

<example framework="nsh">
use puniyu_design::{SpaceAlign, space, styles::color};

space([text("设计"), text("组件库"), text("开发指南"), text("更新日志")])
    .vertical(%%vertical%%).align(SpaceAlign::%%case:align%%)
    .gap(%%nsh:gap%%.0).wrap(%%nsh:wrap%%)
</example>

<example framework="flutter">
PSpace(
  direction: Axis.%%enum:direction%%,
  align: WrapCrossAlignment.%%enum:align%%,
  gap: %%dart:gap%%,
  wrap: %%dart:wrap%%,
  children: const [Text('设计'), Text('组件库'), Text('开发指南'), Text('更新日志')],
)
</example>
