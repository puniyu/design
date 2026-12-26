<script lang="ts">
import { definePlayground, type PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'space.title', group: 'group.basics', order: 17, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed } from 'vue'
import { PButton, PSpace } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const { controls, values } = definePlayground({
  direction: ['horizontal', 'vertical'], align: ['center', 'start', 'end'],
  gap: { default: 8, min: 0, max: 32 }, wrap: true,
})
const presets = ['space.compact', 'space.vertical', 'space.wrap'] as const
function reset(preset: typeof presets[number] = 'space.compact') {
  values.value = {
    direction: preset === 'space.vertical' ? 'vertical' : 'horizontal',
    align: preset === 'space.vertical' ? 'start' : 'center',
    gap: preset === 'space.compact' ? 8 : 16, wrap: preset !== 'space.vertical',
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
  <span>${escapeMarkup(demo('space.design'))}</span><span>${escapeMarkup(demo('space.componentLibrary'))}</span><span>${escapeMarkup(demo('space.developerGuide'))}</span><span>${escapeMarkup(demo('space.changelog'))}</span>
</PSpace>`)
</script>

<template>
  <Playground v-model:values="values" :controls :tokens :example :imports="['PSpace']" @reset="reset()">
    <template #default>
      <PSpace v-bind="values">
        <span>{{ demo('space.design') }}</span><span>{{ demo('space.componentLibrary') }}</span><span>{{ demo('space.developerGuide') }}</span><span>{{ demo('space.changelog') }}</span>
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
    <span>%%markup:space.design%%</span><span>%%markup:space.componentLibrary%%</span><span>%%markup:space.developerGuide%%</span><span>%%markup:space.changelog%%</span>
  </PSpace>
}
</example>

<example framework="nsh">
use puniyu_design::{SpaceAlign, space, styles::color};

space([text("%%rust:space.design%%"), text("%%rust:space.componentLibrary%%"), text("%%rust:space.developerGuide%%"), text("%%rust:space.changelog%%")])
    .vertical(%%vertical%%).align(SpaceAlign::%%case:align%%)
    .gap(%%nsh:gap%%.0).wrap(%%nsh:wrap%%)
</example>

<example framework="flutter">
PSpace(
  direction: Axis.%%enum:direction%%,
  align: WrapCrossAlignment.%%enum:align%%,
  gap: %%dart:gap%%,
  wrap: %%dart:wrap%%,
  children: const [Text('%%dart:space.design%%'), Text('%%dart:space.componentLibrary%%'), Text('%%dart:space.developerGuide%%'), Text('%%dart:space.changelog%%')],
)
</example>
