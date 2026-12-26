<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '统计数值', group: '展示', order: 120, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed } from 'vue'
import { PButton, PStatistic } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ metric: ['本月收入', '退款金额', '累计销售额', '四舍五入'], precision: { options: [0, 1, 2, 3], default: 2 }, german: false })
const presets: { label: string, values: Partial<typeof values.value> }[] = [
  { get label() { return demo('本月收入') }, values: {} },
  { get label() { return demo('退款金额') }, values: { metric: '退款金额', german: true } },
  { get label() { return demo('四舍五入') }, values: { metric: '四舍五入', precision: 2 } },
  { get label() { return demo('整数销售额') }, values: { metric: '累计销售额', precision: 0 } },
]

const amounts = { 本月收入: 12864.5, 退款金额: 349.95, 累计销售额: 1256800.75, 四舍五入: 1.005 }

const tokens = computed(() => ({
  german: String(values.value.german),
  label: demo(values.value.metric),
  metricLabel: JSON.stringify(demo(values.value.metric)),
  amount: String(amounts[values.value.metric]),
  precision: String(values.value.precision),
}))
const setupCode = computed(() => `import { ref } from 'vue'

const german = ref(${tokens.value.german})`)
const example = computed(() => `<PStatistic label="${tokens.value.label}" :value="${tokens.value.amount}" :precision="${tokens.value.precision}" :locale="german ? 'de-DE' : 'zh-CN'">
  <template #default="{ formatted }">¥{{ formatted }}</template>
</PStatistic>
<PButton @click="german = !german">{{ german ? '${demo('使用中文格式')}' : '${demo('使用德语格式')}' }}</PButton>`)
</script>

<template>
  <Playground v-model:values="values" :controls :presets :tokens :example :setup-code="setupCode" :imports="['PButton', 'PStatistic']">
    <PStatistic :label="demo(values.metric)" :value="amounts[values.metric]" :precision="values.precision" :locale="values.german ? 'de-DE' : 'zh-CN'">
      <template #default="{ formatted }">¥{{ formatted }}</template>
    </PStatistic>
    <PButton @click="values.german = !values.german">{{ values.german ? demo('使用中文格式') : demo('使用德语格式') }}</PButton>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PStatistic } from '@puniyu/design/react'

export default function Example() {
  const [german, setGerman] = useState(%%german%%)
  return <>
    <PStatistic label="%%label%%" value={%%amount%%} precision={%%precision%%} locale={german ? 'de-DE' : 'zh-CN'} renderValue={amount => '¥' + amount} />
    <PButton onClick={() => setGerman(!german)}>{german ? '使用中文格式' : '使用德语格式'}</PButton>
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
            .child(button(if german.get() { "使用中文格式" } else { "使用德语格式" })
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
      child: Text(german ? '使用中文格式' : '使用德语格式'),
    ),
  ],
)
</example>
