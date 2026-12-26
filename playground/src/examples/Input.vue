<script lang="ts">
import { type PlaygroundMeta, type Values, sizes, type Size, fieldExample, fieldSetup } from '@/components/Playground/definePlayground'

export const meta = { title: '输入框', group: '表单', order: 20, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { PButton, PInput } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const fields = {
  text: ['昵称', '小樱', '昵称已被使用，请换一个昵称。'],
  search: ['搜索组件', '输入组件名称', '关键词过短，请输入至少两个字。'],
  password: ['密码', '请输入演示密码', '密码过短，请输入至少八个字符。'],
  email: ['电子邮箱', 'name@example.com', '邮箱格式有误，请输入完整地址，如 name@example.com。'],
  url: ['网站地址', 'https://example.com', '地址缺少协议，请以 https:// 开头。'],
  tel: ['手机号码', '请输入手机号码', '号码格式有误，请输入 11 位数字。'],
} as const
type FieldType = keyof typeof fields
const presets = ['text', 'search', 'password', 'email'] as const
const type = ref<FieldType>('text')
const value = ref('')
const count = computed(() => Array.from(value.value).length)
const field = computed(() => fields[type.value])

const controls = {
  placeholder: fields.text[1] as string,
  size: sizes,
  disabled: false,
  readonly: false,
  'aria-invalid': false,
}
const values = ref({ ...controls, size: 'md' as Size })

function clear() {
  value.value = ''
  document.getElementById('field')?.focus()
}

function changeType() {
  value.value = ''
  values.value.placeholder = field.value[1]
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
  flutterCaption: type.value === 'password' ? 'null' : "'${value.runes.length} 字符'",
  caption: type.value === 'password' ? '' : '\n        <span className="caption">{Array.from(value).length} 字符</span>',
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

const share = computed(() => ({
  controls: { type: Object.keys(fields), emailError: false },
  values: { type: type.value, emailError: type.value === 'email' && values.value['aria-invalid'] && value.value === 'sakura@' },
  restore(state: Values) {
    if (typeof state.type === 'string' && Object.hasOwn(fields, state.type)) {
      reset(state.type as FieldType, state.type === 'email' && state.emailError === true)
    }
  },
}))
</script>

<template>
  <Playground :share v-model:values="values" :controls="controls"
    :tokens="tokens"
    :example="example" :setup-code="fieldSetup" @reset="reset()">
    <template #default>
      <div class="field">
        <div class="row">
          <label for="field">{{ field[0] }}</label>
          <span v-if="type !== 'password'" class="caption">{{ count }} 字符</span>
        </div>
        <PInput id="field" v-model="value" :type v-bind="values"
          :aria-invalid="values['aria-invalid'] || undefined" :aria-describedby="values['aria-invalid'] ? 'field-error' : undefined" />
        <p v-if="values['aria-invalid']" id="field-error" role="alert">{{ field[2] }}</p>
      </div>
    </template>
    <template #status>
      <button class="tool" :disabled="values.disabled || values.readonly || !value" @click="clear">清空</button>
    </template>
    <template #controls>
      <label>type
        <select v-model="type" @change="changeType">
          <option v-for="(_, key) in fields" :key="key">{{ key }}</option>
        </select>
      </label>
    </template>
    <template #presets>
      <PButton v-for="key in presets" :key="key" variant="secondary" @click="reset(key)">{{ fields[key][0] }}</PButton>
      <PButton variant="secondary" @click="reset('email', true)">邮箱格式错误</PButton>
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
    let label = "%%label%%";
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
            .child(text(move || if kind == InputType::Password { String::new() } else { format!("{} 字符", value.get().chars().count()) })))
        .child(input(value).kind(kind).label(label).element_ref(target)
            .placeholder(%%nsh:placeholder%%).size(Size::%%nshSize%%)
            .disabled(%%nsh:disabled%%).readonly(%%nsh:readonly%%).invalid(invalid).described_by(error))
        .child(when(move || invalid, move || {
            text("%%error%%").element_ref(&error).text_color(AdaptiveColor::rgb(danger.light, danger.dark))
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
        <label htmlFor="field">%%label%%</label>%%caption%%
      </div>
      <PInput id="field" type="%%type%%"%%attrs%%%%readonly%%
        placeholder={%%placeholder%%}%%invalid%%
        value={value} onChange={event => setValue(event.currentTarget.value)} />
      {%%showError%% && <p id="field-error" role="alert">%%error%%</p>}
    </div>
  )
}
</example>
