<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, fieldExample, fieldSetup } from '@/components/Playground/definePlayground'

export const meta = { title: 'input.title', group: 'group.form', order: 20, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { useDemoDefault } from '@/i18n/demo'
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { dartString } from '@/components/Playground/flutter'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PInput } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const fields = {
  text: ['input.nickname', 'input.sakura', 'input.nicknameTaken'],
  search: ['input.searchComponents', 'input.enterAComponentName', 'input.searchTooShort'],
  password: ['input.password', 'input.enterTheDemoPassword', 'input.passwordTooShort'],
  email: ['input.emailAddress', 'name@example.com', 'input.invalidEmail'],
  url: ['input.website', 'https://example.com', 'input.invalidUrl'],
  tel: ['input.phoneNumber', 'input.enterYourPhoneNumber', 'input.invalidPhone'],
} as const
type FieldType = keyof typeof fields
const presets = ['text', 'search', 'password', 'email'] as const
const type = ref<FieldType>('text')
const value = ref('')
const count = computed(() => Array.from(value.value).length)
const field = computed(() => fields[type.value].map(demo))

const controls = {
  placeholder: demo(fields.text[1]),
  size: sizes,
  disabled: false,
  readonly: false,
  'aria-invalid': false,
}
const values = ref({ ...controls, size: 'md' as Size })

const resetPlaceholder = useDemoDefault(values, 'placeholder', () => field.value[1])

function clear() {
  value.value = ''
  document.getElementById('field')?.focus()
}

function changeType() {
  value.value = ''
  resetPlaceholder()
}

function reset(next: FieldType = 'text', error = false) {
  type.value = next
  values.value = { ...controls, size: 'md', 'aria-invalid': error }
  changeType()
  if (error) value.value = 'sakura@'
}

const tokens = computed<Record<string, string>>(() => ({
  fieldValue: JSON.stringify(type.value === 'password' ? '' : value.value),
  attrs: ` size="${values.value.size}"${values.value.disabled ? ' disabled' : ''}`,
  label: field.value[0],
  type: type.value,
  flutterCaption: type.value === 'password' ? 'null' : `'\${value.runes.length} ${dartString(demo('input.characters')).slice(1, -1)}'`,
  caption: type.value === 'password' ? '' : `\n        <span className="caption">{Array.from(value).length} ${escapeMarkup(demo('input.characters'))}</span>`,
  readonly: values.value.readonly ? ' readOnly' : '',
  placeholder: JSON.stringify(values.value.placeholder),
  invalid: values.value['aria-invalid'] ? ' aria-invalid aria-describedby="field-error"' : '',
  error: field.value[2],
  flutterError: JSON.stringify(values.value['aria-invalid'] ? field.value[2] : null),
  showError: String(values.value['aria-invalid']),
}))

const example = computed(() => fieldExample('PInput', field.value[0],
  type.value === 'text' ? '' : ` type="${type.value}"`, {
    ...values.value,
    message: values.value['aria-invalid'] ? field.value[2] : '',
  }))
</script>

<template>
  <Playground v-model:values="values" :controls="controls"
    :tokens="tokens"
    :example="example" :setup-code="fieldSetup" @reset="reset()">
    <template #default>
      <div class="field">
        <div class="row">
          <label for="field">{{ field[0] }}</label>
          <span v-if="type !== 'password'" class="caption">{{ count }} {{ demo('input.characters') }}</span>
        </div>
        <PInput id="field" v-model="value" :type v-bind="values"
          :aria-invalid="values['aria-invalid'] || undefined" :aria-describedby="values['aria-invalid'] ? 'field-error' : undefined" />
        <p v-if="values['aria-invalid']" id="field-error" role="alert">{{ field[2] }}</p>
      </div>
    </template>
    <template #controls>
      <label>type
        <select v-model="type" @change="changeType">
          <option v-for="(_, key) in fields" :key="key">{{ key }}</option>
        </select>
      </label>
    </template>
    <template #presets>
      <PButton variant="secondary" :disabled="values.disabled || values.readonly || !value" @click="clear">{{ demo('input.clear') }}</PButton>
      <PButton v-for="key in presets" :key="key" variant="secondary" @click="reset(key)">{{ demo(fields[key][0]) }}</PButton>
      <PButton variant="secondary" @click="reset('email', true)">{{ demo('input.invalidEmailFormat') }}</PButton>
    </template>
  </Playground>
</template>

<example framework="flutter">
String value = %%dart:fieldValue%%;
// ---
SizedBox(width: 320, child: PFormItem(
  name: 'field', label: %%dart:label%%,
  caption: %%flutterCaption%%,
  error: %%dart:flutterError%%,
  child: PInput(value: value, type: PInputType.%%enum:type%%,
    size: PSize.%%enum:size%%, placeholder: %%dart:placeholder%%,
    disabled: %%dart:disabled%%, readOnly: %%dart:readonly%%,
    onChanged: (next) => setState(() => value = next)),
))
</example>

<example framework="nsh">
use puniyu_design::{input, InputType, styles::color, Size};
{
    let label = "%%rust:label%%";
    let invalid = %%nsh:aria-invalid%%;
    let kind = match "%%type%%" {
        "search" => InputType::Search,
        "password" => InputType::Password,
        "email" => InputType::Email,
        "url" => InputType::Url,
        "tel" => InputType::Tel,
        _ => InputType::Text,
    };
    let initial = if invalid && kind == InputType::Email { "sakura@" } else { "" };
    let value = signal(initial.to_string());
    let target = element_ref();
    let error = element_ref();
    let danger = color::DANGER_FOREGROUND;
    view().w_full().max_w(px(320.)).gap(px(8.))
        .child(view().flex_row().gap(px(8.))
            .child(text(label).on_press(move || target.focus()))
            .child(text(move || if kind == InputType::Password { String::new() } else { format!("{} %%format:input.characters%%", value.get().chars().count()) })))
        .child(input(value).kind(kind).label(label).element_ref(target)
            .placeholder(%%nsh:placeholder%%).size(Size::%%nshSize%%)
            .disabled(%%nsh:disabled%%).readonly(%%nsh:readonly%%).invalid(invalid).described_by(error))
        .child(when(move || invalid, move || {
            text("%%rust:error%%").element_ref(&error).text_color(AdaptiveColor::rgb(danger.light, danger.dark))
        }))
}
</example>

<example framework="react">
import { useState } from 'react'
import { PInput } from '@puniyu/design/react'

export default function Example() {
  const [value, setValue] = useState('')
  return (
    <div className="field">
      <div className="row">
        <label htmlFor="field">%%markup:label%%</label>%%caption%%
      </div>
      <PInput id="field" type="%%type%%"%%attrs%%%%readonly%%
        placeholder={%%placeholder%%}%%invalid%%
        value={value} onChange={event => setValue(event.currentTarget.value)} />
      {%%showError%% && <p id="field-error" role="alert">%%markup:error%%</p>}
    </div>
  )
}
</example>
