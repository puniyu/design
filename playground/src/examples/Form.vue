<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '表单', group: '表单', order: 71 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { reactive, ref } from 'vue'
import { PButton, PForm, PFormItem, PInput } from '@puniyu/design/vue'

const nickname = ref<string>()
const model = reactive({
  get nickname() { return nickname.value ?? demo('小樱') },
  set nickname(value: string) { nickname.value = value },
  email: '',
})
const saved = ref('')

function checkEmail(value: unknown) {
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(String(value))) return demo('请输入完整的邮箱地址')
}
</script>

<template>
  <PForm style="width: min(100%, 320px); min-width: 0" :model @submit="saved = model.email" @reset="saved = ''; nickname = undefined">
    <PFormItem v-slot="{ field }" name="nickname" :label="demo('昵称')" required>
      <PInput v-model="model.nickname" v-bind="field" />
    </PFormItem>
    <PFormItem v-slot="{ field }" name="email" :label="demo('联系邮箱')" required :validator="checkEmail">
      <PInput v-model="model.email" v-bind="field" type="email" placeholder="you@example.com" />
    </PFormItem>
    <div style="display: flex; flex-wrap: wrap; gap: 8px">
      <PButton type="submit">{{ demo('保存资料') }}</PButton>
      <PButton type="reset" variant="secondary">{{ demo('重置') }}</PButton>
    </div>
    <output v-if="saved">{{ demo('已保存联系邮箱') }} {{ saved }}</output>
  </PForm>
</template>

<example framework="flutter">
final form = GlobalKey<PFormState>();
String saved = '';
// ---
SizedBox(width: 320, child: PForm(
  key: form,
  onSubmit: (data) => setState(() => saved = data['email']!),
  onReset: () => setState(() => saved = ''),
  children: [
    const PFormItem(name: 'nickname', label: '昵称', required: true,
      child: PInput(initialValue: '小樱')),
    PFormItem(name: 'email', label: '联系邮箱', required: true,
      validator: (value) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value)
          ? null : '请输入完整的邮箱地址',
      child: const PInput(type: PInputType.email, placeholder: 'you@example.com')),
    Wrap(spacing: 8, runSpacing: 8, children: [
      PButton(onPressed: () => form.currentState!.submit(), child: const Text('保存资料')),
      PButton(variant: PButtonVariant.secondary,
        onPressed: () => form.currentState!.reset(), child: const Text('重置')),
    ]),
    if (saved.isNotEmpty) Text('已保存联系邮箱 $saved'),
  ],
))
</example>

<example framework="nsh">
use puniyu_design::{form, form_item, input, InputType};
{
    let nickname = signal("小樱".to_string());
    let email = signal(String::new());
    let saved = signal(String::new());
    view().w_full().max_w(px(320.)).gap(px(8.))
        .child(form()
            .item(form_item("昵称", input(nickname)).required(true))
            .item(form_item("联系邮箱", input(email).kind(InputType::Email)
                .placeholder("you@example.com")).required(true).validator(|value| async move {
                let valid = value.split_once('@').is_some_and(|(name, domain)| {
                    !name.is_empty() && !domain.contains('@') && !value.contains(char::is_whitespace)
                        && domain.split_once('.').is_some_and(|(host, suffix)| !host.is_empty() && !suffix.is_empty())
                });
                (!valid).then(|| "请输入完整的邮箱地址".to_string())
            }))
            .reset_button()
            .on_submit(move || saved.set(email.get()))
            .on_reset(move || saved.set(String::new())))
        .child(when(move || !saved.get().is_empty(), move || {
            text(move || format!("已保存联系邮箱 {}", saved.get()))
        }))
}
</example>

<example framework="react">
import { useState } from 'react'
import { PButton, PForm, PFormItem, PInput } from '@puniyu/design/react'

function checkEmail(value: string) {
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value)) return '请输入完整的邮箱地址'
}

export default function Example() {
  const [saved, setSaved] = useState('')
  return <PForm style={{ width: 'min(100%, 320px)', minWidth: 0 }}
    onReset={() => setSaved('')} onSubmit={data => setSaved(String(data.get('email')))}>
    <PFormItem name="nickname" label="昵称" required>
      {field => <PInput {...field} defaultValue="小樱" />}
    </PFormItem>
    <PFormItem name="email" label="联系邮箱" required validator={checkEmail}>
      {field => <PInput {...field} type="email" placeholder="you@example.com" />}
    </PFormItem>
    <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
      <PButton type="submit">保存资料</PButton>
      <PButton type="reset" variant="secondary">重置</PButton>
    </div>
    {saved && <output>已保存联系邮箱 {saved}</output>}
  </PForm>
}
</example>
