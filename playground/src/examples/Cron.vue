<script lang="ts">
import { definePlayground, type PlaygroundMeta, sizes } from '@/components/Playground/definePlayground'

export const meta = { title: 'Cron 表达式', group: '表单', order: 86, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PCron } from '@puniyu/design/vue'
import { t } from '@/locale'
import Playground from '@/components/Playground/index.vue'
import { nshTokens } from '@/components/Playground/nsh'

const initial = '0 9 * * *'
const value = ref(initial)
const modes = ['auto', 'minute', 'second'] as const
const mode = ref<typeof modes[number]>('auto')
const precision = computed(() => mode.value === 'auto' ? undefined : mode.value)
const { controls, values } = definePlayground({ size: sizes, readonly: false, disabled: false })

function reset() {
  mode.value = 'auto'
  value.value = initial
}

const tokens = computed(() => ({
  expression: JSON.stringify(value.value).replaceAll('<', '\\u003c'),
  rustExpression: nshTokens({}, value.value).nshText!,
  attrs: ` size="${values.value.size}"${precision.value ? ` precision="${precision.value}"` : ''}${values.value.disabled ? ' disabled' : ''}`,
  rustImport: precision.value ? 'CronPrecision, ' : '',
  rustPrecision: precision.value ? `.precision(CronPrecision::${precision.value === 'minute' ? 'Minute' : 'Second'})` : '',
  dartPrecision: precision.value ? `\n  precision: PCronPrecision.${precision.value},` : '',
  readOnly: values.value.readonly ? ' readOnly' : '',
}))
const setupCode = computed(() => `import { ref } from 'vue'

const value = ref(${tokens.value.expression})`)
const example = computed(() => `<PCron v-model="value"${tokens.value.attrs}${values.value.readonly ? ' readonly' : ''} />`)
</script>

<template>
  <Playground v-model:values="values" :controls :tokens :example :setup-code="setupCode" @reset="reset">
    <template #controls>
      <label>{{ t('精度', 'Precision', '精度', '精度') }}
        <select v-model="mode">
          <option value="auto">{{ t('自动识别', 'Auto-detect', '自動識別', '自動判定') }}</option>
          <option value="minute">{{ t('分钟级', 'Minute', '分鐘級', '分単位') }}</option>
          <option value="second">{{ t('秒级', 'Second', '秒級', '秒単位') }}</option>
        </select>
      </label>
    </template>
    <template #default>
      <div class="field">
        <PCron v-model="value" v-bind="values" :precision />
      </div>
    </template>
  </Playground>
</template>

<example framework="nsh">
use puniyu_design::{cron, %%rustImport%%Size};
{
    let value = signal(%%rustExpression%%.to_string());
    cron(value)%%rustPrecision%%.size(Size::%%nshSize%%).disabled(%%nsh:disabled%%).readonly(%%nsh:readonly%%)
}
</example>

<example framework="react">
import { useState } from 'react'
import { PCron } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState(%%expression%%)
  return <PCron value={value} onValueChange={setValue}%%attrs%%%%readOnly%% />
}
</example>

<example framework="flutter">
String value = %%dart:expression%%;
// ---
PCron(
  value: value,%%dartPrecision%%
  size: PSize.%%enum:size%%,
  disabled: %%dart:disabled%%,
  readOnly: %%dart:readonly%%,
  onChanged: (next) => setState(() => value = next),
)
</example>
