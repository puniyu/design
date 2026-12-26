<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, fieldExample, fieldSetup } from '@/components/Playground/definePlayground'

export const meta = { title: '多行输入框', group: '表单', order: 30, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { useDemoDefault } from '@/i18n/demo'
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PTextarea } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const presets = {
  项目简介: 'Sakura 是一套轻巧的界面设计系统。\n为桌面和移动端提供一致的交互体验。',
  备注: '周五前完成首页设计。\n记得补充深色主题的截图。',
  意见反馈: '在手机上编辑长文时，工具栏会挡住最后一行。\n希望输入时能自动留出空间。',
  只读: '本次会议纪要已归档。\n如需更正，请联系记录人。',
  错误: '打开页面\n出错了',
}
const maxlength = 200
const error = '内容过短，请补充细节，至少输入 10 个字符。'
const label = ref('项目简介')
const selected = ref<keyof typeof presets>('项目简介')
const custom = ref<string>()
const value = computed({
  get: () => custom.value ?? demo(presets[selected.value]),
  set: (text: string) => { custom.value = text },
})
const resetCount = ref(0)

const controls = {
  placeholder: demo('介绍项目的目标与用途'),
  rows: { options: [2, 3, 4, 5, 6, 8], default: 4 },
  size: sizes,
  disabled: false,
  readonly: false,
  'aria-invalid': false,
}
const values = ref({ ...controls, size: 'md' as Size, rows: 4 })

const resetPlaceholder = useDemoDefault(values, 'placeholder', () => selected.value === '项目简介'
  ? demo('介绍项目的目标与用途') : demo('请输入') + demo(label.value))

function clear() {
  value.value = ''
  document.getElementById('field')?.focus()
}

function reset(key: keyof typeof presets = '项目简介') {
  resetCount.value++
  label.value = key === '错误' ? '意见反馈' : key === '只读' ? '会议纪要' : key
  selected.value = key
  custom.value = undefined
  values.value = {
    placeholder: '',
    rows: key === '备注' ? 3 : 4,
    size: 'md',
    disabled: false,
    readonly: key === '只读',
    'aria-invalid': key === '错误',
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
      <PButton variant="secondary" :disabled="values.disabled || values.readonly || !value" @click="clear">{{ demo('清空') }}</PButton>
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
    let label = "%%label%%";
    let invalid = %%nsh:aria-invalid%%;
    let initial = match label {
        "备注" => "周五前完成首页设计。\n记得补充深色主题的截图。",
        "会议纪要" => "本次会议纪要已归档。\n如需更正，请联系记录人。",
        "意见反馈" if invalid => "打开页面\n出错了",
        "意见反馈" => "在手机上编辑长文时，工具栏会挡住最后一行。\n希望输入时能自动留出空间。",
        _ => "Sakura 是一套轻巧的界面设计系统。\n为桌面和移动端提供一致的交互体验。",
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
            text("%%error%%").element_ref(&error).text_color(AdaptiveColor::rgb(danger.light, danger.dark))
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
        <label htmlFor="field">%%label%%</label>
        <span className="caption">{value.length} / %%maxlength%%</span>
      </div>
      <PTextarea id="field" rows={%%rows%%} maxLength={%%maxlength%%}%%attrs%%%%readonly%%
        placeholder={%%placeholder%%}%%invalid%%
        value={value} onChange={event => setValue(event.currentTarget.value)} />
      {%%showError%% && <p id="field-error" role="alert">%%error%%</p>}
    </div>
  )
}
</example>
