<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: 'checkbox.title', group: 'group.form', order: 40, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PCheckbox } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const channels = ['checkbox.inAppMessages', 'checkbox.email', 'checkbox.sms']
const presets = ['checkbox.singleCheckbox', 'checkbox.partiallySelected', 'checkbox.allSelected', 'checkbox.disabled'] as const
const single = ref(false)
const checked = ref(false)
const selected = ref(channels.slice(0, 2))
const values = ref({ size: 'md' as Size, disabled: false })
const count = computed(() => selected.value.length)

function reset(preset: typeof presets[number] = 'checkbox.partiallySelected') {
  single.value = preset === 'checkbox.singleCheckbox'
  checked.value = false
  selected.value = channels.slice(0, preset === 'checkbox.allSelected' ? channels.length : 2)
  values.value = { size: 'md', disabled: preset === 'checkbox.disabled' }
}

const tokens = computed<Record<string, string>>(() => ({
  attrs: ` size="${values.value.size}"${values.value.disabled ? ' disabled' : ''}`,
  channels: JSON.stringify(channels.map(demo)),
  checked: JSON.stringify(checked.value),
  selected: JSON.stringify(selected.value.map(demo)),
}))

const setupCode = computed(() => "import { ref } from 'vue'\n\n" + (single.value
  ? `const checked = ref<boolean>(${checked.value})`
  : `const channels = ${JSON.stringify(channels.map(demo))}\nconst selected = ref<string[]>(${JSON.stringify(selected.value.map(demo))})`))

const example = computed(() => {
  const attrs = formAttrs(values.value)
  if (single.value) return `<PCheckbox v-model="checked"${attrs}>${escapeMarkup(demo('checkbox.receiveUpdates'))}</PCheckbox>`
  return `<fieldset>
  <legend>${escapeMarkup(demo('checkbox.notificationMethods'))}</legend>
  <PCheckbox${attrs}
    :model-value="selected.length === channels.length"
    :indeterminate="selected.length > 0 && selected.length < channels.length"
    @update:model-value="selected = $event ? [...channels] : []"
  >${escapeMarkup(demo('checkbox.selectAll'))}</PCheckbox>
  <PCheckbox v-for="channel in channels" :key="channel"
    v-model="selected" name="channels" :value="channel"${attrs}
  >{{ channel }}</PCheckbox>
</fieldset>`
})
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :variant="single ? 'single' : 'group'"
    :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <PCheckbox v-if="single" v-model="checked" v-bind="values">{{ demo('checkbox.receiveUpdates') }}</PCheckbox>
      <fieldset v-else class="notification-demo">
        <legend>{{ demo('checkbox.notificationMethods') }}</legend>
        <PCheckbox v-bind="values" :model-value="count === channels.length"
          :indeterminate="count > 0 && count < channels.length"
          @update:model-value="selected = $event ? [...channels] : []">{{ demo('checkbox.selectAll') }}</PCheckbox>
        <div class="channels">
          <PCheckbox v-for="channel in channels" :key="channel" v-model="selected"
            name="channels" :value="channel" v-bind="values">{{ demo(channel) }}</PCheckbox>
        </div>
      </fieldset>
    </template>
    <template #controls>
      <label>{{ demo('checkbox.selectionMode') }}
        <select v-model="single">
          <option :value="false">{{ demo('checkbox.multipleSelection') }}</option>
          <option :value="true">{{ demo('checkbox.singleCheckbox') }}</option>
        </select>
      </label>
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ demo(preset) }}</PButton>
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
  label: '%%dart:checkbox.receiveUpdates%%', value: checked,
  size: PSize.%%enum:size%%, disabled: %%dart:disabled%%,
  onChanged: (next) => setState(() => checked = next),
)
</example>

<example framework="flutter" variant="group">
final channels = <String>%%dart:channels%%;
List<String> selected = %%dart:selected%%;
// ---
Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
  const Text('%%dart:checkbox.notificationMethods%%'),
  PCheckbox(
    label: '%%dart:checkbox.selectAll%%', value: selected.length == channels.length,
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
    <PCheckbox%%attrs%% checked={checked} onChange={event => setChecked(event.currentTarget.checked)}>%%markup:checkbox.receiveUpdates%%</PCheckbox>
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
      <legend>%%markup:checkbox.notificationMethods%%</legend>
      <PCheckbox%%attrs%% checked={selected.length === channels.length}
        indeterminate={selected.length > 0 && selected.length < channels.length}
        onChange={event => setSelected(event.currentTarget.checked ? [...channels] : [])}>%%markup:checkbox.selectAll%%</PCheckbox>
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
    checkbox("%%rust:checkbox.receiveUpdates%%")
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
        .child(checkbox("%%rust:checkbox.selectAll%%")
            .size(Size::%%nshSize%%)
            .disabled(%%nsh:disabled%%)
            .checked(move || value.get().len() == channels.len())
            .indeterminate(move || !value.get().is_empty() && value.get().len() < channels.len())
            .on_value_change(move |all| value.set(if all { channels.to_vec() } else { vec![] })))
        .child(checkbox_group("%%rust:checkbox.notificationChannels%%", channels.map(|name| ChoiceOption::new(name, name)), value)
            .size(Size::%%nshSize%%)
            .disabled(%%nsh:disabled%%)
            .on_value_change(move |next| value.set(next)))
}
</example>
