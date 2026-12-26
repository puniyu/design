<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, fieldExample, fieldSetup } from '@/components/Playground/definePlayground'

export const meta = { title: 'textarea.title', group: 'group.form', order: 30, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { useDemoDefault } from '@/i18n/demo'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PTextarea } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const presets = {
  'textarea.projectOverview': 'textarea.overviewSample',
  'textarea.notes': 'textarea.notesSample',
  'textarea.feedback': 'textarea.feedbackSample',
  'textarea.readOnly': 'textarea.archiveSample',
  'textarea.error': 'textarea.openingThePageFailed',
}
const maxlength = 200
const error = 'textarea.tooShort'
const label = ref('textarea.projectOverview')
const selected = ref<keyof typeof presets>('textarea.projectOverview')
const custom = ref<string>()
const value = computed({
  get: () => custom.value ?? demo(presets[selected.value]),
  set: (text: string) => { custom.value = text },
})
const resetCount = ref(0)

const controls = {
  placeholder: demo('textarea.overviewPlaceholder'),
  rows: { options: [2, 3, 4, 5, 6, 8], default: 4 },
  size: sizes,
  disabled: false,
  readonly: false,
  'aria-invalid': false,
}
const values = ref({ ...controls, size: 'md' as Size, rows: 4 })

const resetPlaceholder = useDemoDefault(values, 'placeholder', () => selected.value === 'textarea.projectOverview'
  ? demo('textarea.overviewPlaceholder') : demo('textarea.enter') + demo(label.value))

function clear() {
  value.value = ''
  document.getElementById('field')?.focus()
}

function reset(key: keyof typeof presets = 'textarea.projectOverview') {
  resetCount.value++
  label.value = key === 'textarea.error' ? 'textarea.feedback' : key === 'textarea.readOnly' ? 'textarea.meetingNotes' : key
  selected.value = key
  custom.value = undefined
  values.value = {
    placeholder: '',
    rows: key === 'textarea.notes' ? 3 : 4,
    size: 'md',
    disabled: false,
    readonly: key === 'textarea.readOnly',
    'aria-invalid': key === 'textarea.error',
  }
  resetPlaceholder()
}

const tokens = computed<Record<string, string>>(() => ({
  fieldValue: JSON.stringify(value.value),
  attrs: ` size="${values.value.size}"${values.value.disabled ? ' disabled' : ''}`,
  label: demo(label.value),
  rows: String(values.value.rows),
  maxlength: String(maxlength),
  readonly: values.value.readonly ? ' readOnly' : '',
  placeholder: JSON.stringify(values.value.placeholder),
  invalid: values.value['aria-invalid'] ? ' aria-invalid aria-describedby="field-error"' : '',
  error: demo(error),
  flutterError: JSON.stringify(values.value['aria-invalid'] ? demo(error) : null),
  showError: String(values.value['aria-invalid']),
}))

const example = computed(() => fieldExample('PTextarea', demo(label.value),
  ` rows="${values.value.rows}" maxlength="${maxlength}"`, {
    ...values.value,
    message: values.value['aria-invalid'] ? demo(error) : '',
  }))
</script>

<template>
  <Playground v-model:values="values" :controls="controls"
    :tokens="tokens"
    :example="example" :setup-code="fieldSetup" @reset="reset()">
    <template #default>
      <div class="field">
        <div class="row">
          <label for="field">{{ demo(label) }}</label>
          <span class="caption">{{ value.length }} / {{ maxlength }}</span>
        </div>
        <PTextarea :key="`${values.rows}-${values.size}-${resetCount}`" id="field" v-model="value"
          :maxlength v-bind="values"
          :aria-invalid="values['aria-invalid'] || undefined" :aria-describedby="values['aria-invalid'] ? 'field-error' : undefined" />
        <p v-if="values['aria-invalid']" id="field-error" role="alert">{{ demo(error) }}</p>
      </div>
    </template>
    <template #presets>
      <PButton variant="secondary" :disabled="values.disabled || values.readonly || !value" @click="clear">{{ demo('textarea.clear') }}</PButton>
      <PButton v-for="(_, key) in presets" :key="key" variant="secondary" @click="reset(key)">{{ demo(key) }}</PButton>
    </template>
  </Playground>
</template>

<example framework="flutter">
String value = %%dart:fieldValue%%;
// ---
SizedBox(width: 320, child: PFormItem(
  name: 'field', label: %%dart:label%%,
  caption: '${value.length} / %%maxlength%%',
  error: %%dart:flutterError%%,
  child: PTextarea(value: value, rows: %%dart:rows%%, maxLength: %%dart:maxlength%%,
    size: PSize.%%enum:size%%, placeholder: %%dart:placeholder%%,
    disabled: %%dart:disabled%%, readOnly: %%dart:readonly%%,
    onChanged: (next) => setState(() => value = next)),
))
</example>

<example framework="nsh">
use puniyu_design::{textarea, styles::color, Size};
{
    let label = "%%rust:label%%";
    let invalid = %%nsh:aria-invalid%%;
    let initial = match label {
        "%%rust:textarea.notes%%" => "%%rust:textarea.notesDeadline%%\n%%rust:textarea.notesReminder%%",
        "%%rust:textarea.meetingNotes%%" => "%%rust:textarea.archiveNotice%%\n%%rust:textarea.archiveContact%%",
        "%%rust:textarea.feedback%%" if invalid => "%%rust:textarea.openingThePage%%\n%%rust:textarea.failed%%",
        "%%rust:textarea.feedback%%" => "%%rust:textarea.toolbarIssue%%\n%%rust:textarea.toolbarSuggestion%%",
        _ => "Sakura %%rust:textarea.overviewIntro%%\n%%rust:textarea.overviewDetails%%",
    };
    let value = signal(initial.to_string());
    let target = element_ref();
    let error = element_ref();
    let danger = color::DANGER_FOREGROUND;
    view().w_full().max_w(px(320.)).gap(px(8.))
        .child(view().flex_row().gap(px(8.))
            .child(text(label).on_press(move || target.focus()))
            .child(text(move || format!("{} / 200", value.get().encode_utf16().count()))))
        .child(textarea(value).rows(%%nsh:rows%%).max_length(200).label(label).element_ref(target)
            .placeholder(%%nsh:placeholder%%).size(Size::%%nshSize%%)
            .disabled(%%nsh:disabled%%).readonly(%%nsh:readonly%%).invalid(invalid).described_by(error))
        .child(when(move || invalid, move || {
            text("%%rust:error%%").element_ref(&error).text_color(AdaptiveColor::rgb(danger.light, danger.dark))
        }))
}
</example>

<example framework="react">
import { useState } from 'react'
import { PTextarea } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState('')
  return (
    <div className="field">
      <div className="row">
        <label htmlFor="field">%%markup:label%%</label>
        <span className="caption">{value.length} / %%maxlength%%</span>
      </div>
      <PTextarea id="field" rows={%%rows%%} maxLength={%%maxlength%%}%%attrs%%%%readonly%%
        placeholder={%%placeholder%%}%%invalid%%
        value={value} onChange={event => setValue(event.currentTarget.value)} />
      {%%showError%% && <p id="field-error" role="alert">%%markup:error%%</p>}
    </div>
  )
}
</example>
