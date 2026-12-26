<script lang="ts">
import { type PlaygroundMeta, type Values, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: '日期范围选择器', group: '表单', order: 76, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PButton, PDateRangePicker } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const presets = ['默认', '未选择', '日期倒序', '超出范围', '只读', '禁用'] as const
const value = ref<[string, string]>(['2026-04-12', '2026-04-18'])
const values = ref({ size: 'md' as Size, disabled: false, readonly: false, bounded: true })

function reset(preset: typeof presets[number] = presets[0]) {
  activePreset.value = preset
  value.value = preset === '未选择' ? ['', ''] : preset === '日期倒序' ? ['2026-04-18', '2026-04-12']
    : preset === '超出范围' ? ['2025-12-31', '2026-04-18'] : ['2026-04-12', '2026-04-18']
  values.value = { size: 'md', disabled: preset === '禁用', readonly: preset === '只读', bounded: true }
}

const bounds = computed(() => values.value.bounded ? { min: '2026-01-01', max: '2026-12-31' }
  : { min: '0001-01-01', max: '9999-12-31' })
const tokens = computed(() => ({
  start: JSON.stringify(value.value[0]),
  end: JSON.stringify(value.value[1]),
  min: JSON.stringify(bounds.value.min),
  max: JSON.stringify(bounds.value.max),
  attrs: formAttrs(values.value) + (values.value.bounded ? ' min="2026-01-01" max="2026-12-31"' : ''),
  reactReadonly: values.value.readonly ? ' readOnly' : '',
}))
const setupCode = computed(() => `import { ref } from 'vue'

const value = ref<[string, string]>([${tokens.value.start}, ${tokens.value.end}])`)
const example = computed(() => `<PDateRangePicker v-model="value"${tokens.value.attrs}${values.value.readonly ? ' readonly' : ''} />`)

const activePreset = ref<typeof presets[number]>(presets[0])
const share = computed(() => ({
  controls: { rangePreset: presets },
  values: { rangePreset: activePreset.value },
  restore(state: Values) {
    const preset = presets.find(item => item === state.rangePreset)
    if (preset) reset(preset)
  },
}))
</script>

<template>
  <Playground :share v-model:values="values" :controls="{ size: sizes, disabled: false, readonly: false, bounded: true }"
    :tokens="tokens" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <PDateRangePicker v-model="value" v-bind="bounds" :size="values.size" :disabled="values.disabled" :readonly="values.readonly" />
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ preset }}</PButton>
    </template>
  </Playground>
</template>

<example framework="nsh">
use puniyu_design::{date_range_picker, styles::color, Size};
{
    let start = signal(%%start%%.to_string());
    let end = signal(%%end%%.to_string());
    let foreground = color::FOREGROUND;
    view().w_full().text_color(AdaptiveColor::rgb(foreground.light, foreground.dark))
        .child(date_range_picker(start, end).min(%%min%%).max(%%max%%)
            .size(Size::%%nshSize%%).disabled(%%nsh:disabled%%).readonly(%%nsh:readonly%%))
}
</example>

<example framework="react">
import { useState } from 'react'
import { PDateRangePicker } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState<[string, string]>([%%start%%, %%end%%])
  return <PDateRangePicker value={value} onValueChange={setValue}%%attrs%%%%reactReadonly%% />
}
</example>

<example framework="flutter">
(String, String) value = (%%dart:start%%, %%dart:end%%);
// ---
PDateRangePicker(
  value: value,
  min: %%dart:min%%,
  max: %%dart:max%%,
  size: PSize.%%enum:size%%,
  disabled: %%dart:disabled%%,
  readOnly: %%dart:readonly%%,
  onChanged: (next) => setState(() => value = next),
)
</example>
