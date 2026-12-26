<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: 'select.title', group: 'group.form', order: 70, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PSelect } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const remindersByMinute: Record<number, string> = { 5: 'select.fiveMinutesBefore', 15: 'select.fifteenMinutesBefore', 30: 'select.thirtyMinutesBefore', 60: 'select.sixtyMinutesBefore' }
const options = [5, 15, 30, 60]
const presets = ['select.fiveMinutes', 'select.thirtyMinutes', 'select.disabled', 'select.searchable', 'select.multipleSelection'] as const
const choices = computed(() => [0, ...options].map(value => ({
  value, label: value ? demo(remindersByMinute[value]) : demo('select.onTime'), disabled: value === 15,
})))
const mode = ref<typeof presets[number]>(presets[0])
const multiple = computed(() => mode.value === 'select.multipleSelection')
const custom = computed(() => multiple.value || mode.value === 'select.searchable')
const reminders = ref([0, 30])
const minutes = ref(5)
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  mode.value = preset
  reminders.value = [0, 30]
  minutes.value = preset === 'select.thirtyMinutes' ? 30 : 5
  values.value = { size: 'md', disabled: preset === 'select.disabled' }
}

const tokens = computed<Record<string, string>>(() => ({
  attrs: ` size="${values.value.size}"${values.value.disabled ? ' disabled' : ''}`,
  options: JSON.stringify(custom.value ? choices.value : options),
  minutes: String(minutes.value),
  reminders: JSON.stringify(reminders.value),
}))

const setupCode = computed(() => `import { ref } from 'vue'

const options = ${JSON.stringify(custom.value ? choices.value : options)}
const minutes = ref<number${multiple.value ? '[]' : ''}>(${JSON.stringify(multiple.value ? reminders.value : minutes.value)})`)

const example = computed(() => {
  const attrs = formAttrs(values.value)
  if (custom.value) return `<label for="reminder">${escapeMarkup(demo('select.reminderTime'))}</label>
<PSelect id="reminder" v-model="minutes" :options="options" searchable${multiple.value ? ' multiple' : ''} placeholder="${escapeMarkup(demo('select.selectReminderTime'))}"${attrs} />`
  return `<label>${escapeMarkup(demo('select.reminderTime'))}
  <PSelect v-model="minutes"${attrs}>
    <option v-for="option in options" :key="option" :value="option">${escapeMarkup(demo('select.earlyBy'))} {{ option }} ${escapeMarkup(demo('select.minutes'))}</option>
  </PSelect>
</label>`
})
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :variant="multiple ? 'multiple' : custom ? 'searchable' : 'native'"
    :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <div v-if="custom" class="reminder-demo">
        <label for="reminder">{{ demo('select.reminderTime') }}</label>
        <PSelect v-if="multiple" id="reminder" v-model="reminders" :options="choices" searchable multiple
          :placeholder="demo('select.selectReminderTime')" v-bind="values" />
        <PSelect v-else id="reminder" v-model="minutes" :options="choices" searchable :placeholder="demo('select.selectReminderTime')" v-bind="values" />
      </div>
      <label v-else class="reminder-demo">{{ demo('select.reminderTime') }}
        <PSelect v-model="minutes" v-bind="values">
          <option v-for="option in options" :key="option" :value="option">{{ demo('select.earlyBy') }} {{ option }} {{ demo('select.minutes') }}</option>
        </PSelect>
      </label>
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ demo(preset) }}</PButton>
    </template>
  </Playground>
</template>

<style>
.reminder-demo, .reminder-demo label { display: grid; gap: 8px; width: min(100%, 320px); }
</style>

<example framework="react" variant="native">
import { useState } from 'react'
import { PSelect } from '@puniyu/design/react'

export default function Example() {
  const options = %%options%%
  const [minutes, setMinutes] = useState(%%minutes%%)
  return (
    <label>%%markup:select.reminderTime%%
      <PSelect%%attrs%% value={minutes} onValueChange={(value: string) => setMinutes(Number(value))}>
        {options.map(option => <option key={option} value={option}>%%markup:select.earlyBy%% {option} %%markup:select.minutes%%</option>)}
      </PSelect>
    </label>
  )
}
</example>

<example framework="react" variant="searchable">
import { useState } from 'react'
import { PSelect } from '@puniyu/design/react'

export default function Example() {
  const options = %%options%%
  const [minutes, setMinutes] = useState(%%minutes%%)
  return (
    <div>
      <label htmlFor="reminder">%%markup:select.reminderTime%%</label>
      <PSelect id="reminder" options={options} searchable placeholder="%%markup:select.selectReminderTime%%"%%attrs%%
        value={minutes} onValueChange={setMinutes} />
    </div>
  )
}
</example>

<example framework="react" variant="multiple">
import { useState } from 'react'
import { PSelect } from '@puniyu/design/react'

export default function Example() {
  const options = %%options%%
  const [reminders, setReminders] = useState<number[]>(%%reminders%%)
  return (
    <div>
      <label htmlFor="reminder">%%markup:select.reminderTime%%</label>
      <PSelect id="reminder" options={options} searchable placeholder="%%markup:select.selectReminderTime%%"%%attrs%%
        multiple value={reminders} onValueChange={setReminders} />
    </div>
  )
}
</example>

<example framework="flutter" variant="native">
int value = %%dart:minutes%%;
// ---
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
  const Text('%%dart:select.reminderTime%%'),
  const SizedBox(height: 8),
  PSelect<int>(
    label: '%%dart:select.reminderTime%%',
    options: [for (final n in <int>%%dart:options%%) POption(value: n, label: '%%dart:select.earlyBy%% $n %%dart:select.minutes%%')],
    value: value,
    size: PSize.%%enum:size%%,
    disabled: %%dart:disabled%%,
    onChanged: (next) => setState(() => value = next),
  ),
])
</example>

<example framework="flutter" variant="searchable">
int value = %%dart:minutes%%;
// ---
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
  const Text('%%dart:select.reminderTime%%'),
  const SizedBox(height: 8),
  PSelect<int>(
    label: '%%dart:select.reminderTime%%',
    options: const [
      POption(value: 0, label: '%%dart:select.onTime%%'),
      POption(value: 5, label: '%%dart:select.fiveMinutesBefore%%'),
      POption(value: 15, label: '%%dart:select.fifteenMinutesBefore%%', disabled: true),
      POption(value: 30, label: '%%dart:select.thirtyMinutesBefore%%'),
      POption(value: 60, label: '%%dart:select.sixtyMinutesBefore%%'),
    ],
    searchable: true,
    placeholder: '%%dart:select.selectReminderTime%%',
    value: value,
    size: PSize.%%enum:size%%,
    disabled: %%dart:disabled%%,
    onChanged: (next) => setState(() => value = next),
  ),
])
</example>

<example framework="flutter" variant="multiple">
List<int> value = %%dart:reminders%%;
// ---
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
  const Text('%%dart:select.reminderTime%%'),
  const SizedBox(height: 8),
  PSelect<int>.multiple(
    label: '%%dart:select.reminderTime%%',
    options: const [
      POption(value: 0, label: '%%dart:select.onTime%%'),
      POption(value: 5, label: '%%dart:select.fiveMinutesBefore%%'),
      POption(value: 15, label: '%%dart:select.fifteenMinutesBefore%%', disabled: true),
      POption(value: 30, label: '%%dart:select.thirtyMinutesBefore%%'),
      POption(value: 60, label: '%%dart:select.sixtyMinutesBefore%%'),
    ],
    searchable: true,
    placeholder: '%%dart:select.selectReminderTime%%',
    value: value,
    size: PSize.%%enum:size%%,
    disabled: %%dart:disabled%%,
    onChanged: (next) => setState(() => value = next),
  ),
])
</example>

<example framework="nsh" variant="native">
use puniyu_design::{select, ChoiceOption, Size};

{
    let value = signal(%%minutes%%);
    let options = %%options%%.map(|n| ChoiceOption::new(n, format!("%%format:select.earlyBy%% {n} %%format:select.minutes%%")));
    select("%%rust:select.reminderTime%%", options, value)
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>

<example framework="nsh" variant="searchable">
use puniyu_design::{searchable_select, ChoiceOption, Size};

{
    let value = signal(%%minutes%%);
    let options = [0, 5, 15, 30, 60].map(|n| {
        let label = if n == 0 { "%%rust:select.onTime%%".to_owned() } else { format!("%%format:select.earlyBy%% {n} %%format:select.minutes%%") };
        ChoiceOption::new(n, label).disabled(n == 15)
    });
    searchable_select("%%rust:select.reminderTime%%", options, value, "%%rust:select.selectReminderTime%%")
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>

<example framework="nsh" variant="multiple">
use puniyu_design::{multiple_select, ChoiceOption, Size};

{
    let value = signal(%%reminders%%.to_vec());
    let options = [0, 5, 15, 30, 60].map(|n| {
        let label = if n == 0 { "%%rust:select.onTime%%".to_owned() } else { format!("%%format:select.earlyBy%% {n} %%format:select.minutes%%") };
        ChoiceOption::new(n, label).disabled(n == 15)
    });
    multiple_select("%%rust:select.reminderTime%%", options, value, "%%rust:select.selectReminderTime%%")
        .size(Size::%%nshSize%%)
        .disabled(%%nsh:disabled%%)
        .on_value_change(move |next| value.set(next))
}
</example>
