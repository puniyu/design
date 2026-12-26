<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'statistic.title', group: 'group.display', order: 120, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { vueLiteral } from '@/i18n/example'
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed } from 'vue'
import { PButton, PStatistic } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ metric: ['statistic.monthlyIncome', 'statistic.refundAmount', 'statistic.totalSales', 'statistic.rounding'], precision: { options: [0, 1, 2, 3], default: 2 }, german: false })
const presets: { label: string, values: Partial<typeof values.value> }[] = [
  { get label() { return demo('statistic.monthlyIncome') }, values: {} },
  { get label() { return demo('statistic.refundAmount') }, values: { metric: 'statistic.refundAmount', german: true } },
  { get label() { return demo('statistic.rounding') }, values: { metric: 'statistic.rounding', precision: 2 } },
  { get label() { return demo('statistic.wholeNumberSales') }, values: { metric: 'statistic.totalSales', precision: 0 } },
]

const amounts = { 'statistic.monthlyIncome': 12864.5, 'statistic.refundAmount': 349.95, 'statistic.totalSales': 1256800.75, 'statistic.rounding': 1.005 }

const tokens = computed(() => ({
  german: String(values.value.german),
  label: demo(values.value.metric),
  metricLabel: JSON.stringify(demo(values.value.metric)),
  amount: String(amounts[values.value.metric]),
  precision: String(values.value.precision),
}))
const setupCode = computed(() => `import { ref } from 'vue'

const german = ref(${tokens.value.german})`)
const example = computed(() => `<PStatistic label="${escapeMarkup(tokens.value.label)}" :value="${tokens.value.amount}" :precision="${tokens.value.precision}" :locale="german ? 'de-DE' : 'zh-CN'">
  <template #default="{ formatted }">¥{{ formatted }}</template>
</PStatistic>
<PButton @click="german = !german">{{ german ? ${vueLiteral(demo('statistic.useChineseFormat'))} : ${vueLiteral(demo('statistic.useGermanFormat'))} }}</PButton>`)
</script>

<template>
  <Playground v-model:values="values" :controls :presets :tokens :example :setup-code="setupCode" :imports="['PButton', 'PStatistic']">
    <PStatistic :label="demo(values.metric)" :value="amounts[values.metric]" :precision="values.precision" :locale="values.german ? 'de-DE' : 'zh-CN'">
      <template #default="{ formatted }">¥{{ formatted }}</template>
    </PStatistic>
    <PButton @click="values.german = !values.german">{{ values.german ? demo('statistic.useChineseFormat') : demo('statistic.useGermanFormat') }}</PButton>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PStatistic } from '@puniyu/design/react'

export default function Example() {
  const [german, setGerman] = useState(%%german%%)
  return <>
    <PStatistic label="%%markup:label%%" value={%%amount%%} precision={%%precision%%} locale={german ? 'de-DE' : 'zh-CN'} renderValue={amount => '¥' + amount} />
    <PButton onClick={() => setGerman(!german)}>{german ? '%%js:statistic.useChineseFormat%%' : '%%js:statistic.useGermanFormat%%'}</PButton>
  </>
}
</example>

<example framework="nsh">
use puniyu_design::{button, statistic};

{
    let german = signal(%%nsh:german%%);
    dynamic(move || {
        view().gap(px(12.0))
            .child(statistic(%%metricLabel%%, %%amount%%)
                .precision(%%nsh:precision%%)
                .locale(if german.get() { "de-DE" } else { "zh-CN" })
                .render_value(|formatted, _| text(format!("¥{formatted}"))))
            .child(button(if german.get() { "%%rust:statistic.useChineseFormat%%" } else { "%%rust:statistic.useGermanFormat%%" })
                .on_press(move || german.set(!german.get())))
    })
}
</example>

<example framework="flutter">
bool german = %%dart:german%%;
// ---
Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: [
    PStatistic(
      label: %%dart:metricLabel%%,
      value: %%amount%%,
      precision: %%dart:precision%%,
      locale: german ? 'de-DE' : 'zh-CN',
      renderValue: (amount, _) => Text('¥$amount'),
    ),
    PButton(
      onPressed: () => setState(() => german = !german),
      child: Text(german ? '%%dart:statistic.useChineseFormat%%' : '%%dart:statistic.useGermanFormat%%'),
    ),
  ],
)
</example>
