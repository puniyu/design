<script lang="ts">
import { type PlaygroundMeta, type Values, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: '复选框', group: '表单', order: 40, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PButton, PCheckbox } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const channels = ['站内消息', '电子邮件', '手机短信']
const presets = ['单个复选框', '部分选中', '全部选中', '禁用'] as const
const single = ref(false)
const checked = ref(false)
const selected = ref(channels.slice(0, 2))
const values = ref({ size: 'md' as Size, disabled: false })
const count = computed(() => selected.value.length)

function reset(preset: typeof presets[number] = '部分选中') {
  single.value = preset === '单个复选框'
  checked.value = false
  selected.value = channels.slice(0, preset === '全部选中' ? channels.length : 2)
  values.value = { size: 'md', disabled: preset === '禁用' }
}

const tokens = computed<Record<string, string>>(() => ({
  attrs: ` size="${values.value.size}"${values.value.disabled ? ' disabled' : ''}`,
  channels: JSON.stringify(channels),
  checked: JSON.stringify(checked.value),
  selected: JSON.stringify(selected.value),
}))

const setupCode = computed(() => "import { ref } from 'vue'\n\n" + (single.value
  ? `const checked = ref<boolean>(${checked.value})`
  : `const channels = ${JSON.stringify(channels)}\nconst selected = ref<string[]>(${JSON.stringify(selected.value)})`))

const example = computed(() => {
  const attrs = formAttrs(values.value)
  if (single.value) return `<PCheckbox v-model="checked"${attrs}>接收更新通知</PCheckbox>`
  return `<fieldset>
  <legend>通知方式</legend>
  <PCheckbox${attrs}
    :model-value="selected.length === channels.length"
    :indeterminate="selected.length > 0 && selected.length < channels.length"
    @update:model-value="selected = $event ? [...channels] : []"
  >全选</PCheckbox>
  <PCheckbox v-for="channel in channels" :key="channel"
    v-model="selected" name="channels" :value="channel"${attrs}
  >{{ channel }}</PCheckbox>
</fieldset>`
})

const share = computed(() => ({
  controls: { single: false, all: false },
  values: { single: single.value, all: count.value === channels.length },
  restore(state: Values) {
    if (typeof state.single === 'boolean') single.value = state.single
    if (state.all) selected.value = [...channels]
  },
}))
</script>

<template>
  <Playground :share v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :variant="single ? 'single' : 'group'"
    :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <PCheckbox v-if="single" v-model="checked" v-bind="values">接收更新通知</PCheckbox>
      <fieldset v-else class="notification-demo">
        <legend>通知方式</legend>
        <PCheckbox v-bind="values" :model-value="count === channels.length"
          :indeterminate="count > 0 && count < channels.length"
          @update:model-value="selected = $event ? [...channels] : []">全选</PCheckbox>
        <div class="channels">
          <PCheckbox v-for="channel in channels" :key="channel" v-model="selected"
            name="channels" :value="channel" v-bind="values">{{ channel }}</PCheckbox>
        </div>
      </fieldset>
    </template>
    <template #status>
      <output v-if="single">{{ checked ? '已选中' : '未选中' }}</output>
      <output v-else>已选 {{ count }} / {{ channels.length }}</output>
    </template>
    <template #controls>
      <label>选择模式
        <select v-model="single">
          <option :value="false">多选</option>
          <option :value="true">单个复选框</option>
        </select>
      </label>
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ preset }}</PButton>
    </template>
  </Playground>
</template>

<style>
.notification-demo { width: min(100%, 360px); min-width: 0; margin: 0; padding: 0; border: 0; }
.notification-demo legend { padding: 0; margin-bottom: 8px; font-weight: 600; }
.notification-demo .channels { display: flex; flex-wrap: wrap; gap: 4px 20px; margin-top: 8px; padding-top: 8px; border-top: 1px solid var(--line); }
</style>

<example framework="flutter" variant="single">
bool checked = %%dart:checked%%;
// ---
PCheckbox(
  label: '接收更新通知', value: checked,
  size: PSize.%%enum:size%%, disabled: %%dart:disabled%%,
  onChanged: (next) => setState(() => checked = next),
)
</example>

<example framework="flutter" variant="group">
final channels = <String>%%dart:channels%%;
List<String> selected = %%dart:selected%%;
// ---
Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
  const Text('通知方式'),
  PCheckbox(
    label: '全选', value: selected.length == channels.length,
    indeterminate: selected.isNotEmpty && selected.length < channels.length,
    size: PSize.%%enum:size%%, disabled: %%dart:disabled%%,
    onChanged: (next) => setState(() => selected = next ? [...channels] : []),
  ),
  for (final channel in channels)
    PCheckbox(
      label: channel, value: selected.contains(channel),
      size: PSize.%%enum:size%%, disabled: %%dart:disabled%%,
      onChanged: (next) => setState(() {
        if (next) { selected.add(channel); } else { selected.remove(channel); }
      }),
    ),
])
</example>

<example framework="react" variant="single">
import { useState } from 'react'
import { PCheckbox } from '@puniyu/design/react'

export default function Example() {
  const [checked, setChecked] = useState(%%checked%%)
  return (
    <PCheckbox%%attrs%% checked={checked} onChange={event => setChecked(event.currentTarget.checked)}>接收更新通知</PCheckbox>
  )
}
</example>

<example framework="react" variant="group">
import { useState } from 'react'
import { PCheckbox } from '@puniyu/design/react'

export default function Example() {
  const channels = %%channels%%
  const [selected, setSelected] = useState<string[]>(%%selected%%)
  return (
    <fieldset>
      <legend>通知方式</legend>
      <PCheckbox%%attrs%% checked={selected.length === channels.length}
        indeterminate={selected.length > 0 && selected.length < channels.length}
        onChange={event => setSelected(event.currentTarget.checked ? [...channels] : [])}>全选</PCheckbox>
      <div className="channels">
        {channels.map(channel => <PCheckbox key={channel} name="channels" value={channel}%%attrs%%
          checked={selected.includes(channel)} onChange={event => setSelected(event.currentTarget.checked
            ? [...selected, channel] : selected.filter(item => item !== channel))}>{channel}</PCheckbox>)}
      </div>
    </fieldset>
  )
}
</example>

<example framework="nsh" variant="single">
use puniyu_design::{checkbox, Size};

{
    let value = signal(%%checked%%);
    checkbox("接收更新通知")
        .checked(value)
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>

<example framework="nsh" variant="group">
use puniyu_design::{checkbox, checkbox_group, ChoiceOption, Size};

{
    let channels = %%channels%%;
    let value = signal(%%selected%%.to_vec());
    view()
        .gap(px(8.0))
        .child(checkbox("全选")
            .size(Size::%%nshSize%%)
            .disabled(%%nsh:disabled%%)
            .checked(move || value.get().len() == channels.len())
            .indeterminate(move || !value.get().is_empty() && value.get().len() < channels.len())
            .on_value_change(move |all| value.set(if all { channels.to_vec() } else { vec![] })))
        .child(checkbox_group("通知渠道", channels.map(|name| ChoiceOption::new(name, name)), value)
            .size(Size::%%nshSize%%)
            .disabled(%%nsh:disabled%%)
            .on_value_change(move |next| value.set(next)))
}
</example>
