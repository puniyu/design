<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '表单项', group: '表单', order: 72 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { reactive, ref, useTemplateRef } from 'vue'
import { PButton, PForm, PFormItem, PInput } from '@puniyu/design/vue'

const form = useTemplateRef('form')
const available = ref('')
const model = reactive({ username: '' })

async function checkUsername(value: unknown) {
  if (!/^[a-z]{3,16}$/.test(String(value))) return demo('请输入 3 到 16 个小写英文字母')
  await new Promise(resolve => setTimeout(resolve, 400))
  if (value === 'sakura') return demo('这个用户名已被使用，请换一个')
}
</script>

<template>
  <PForm style="width: min(100%, 320px); min-width: 0" ref="form" :model @submit="available = model.username" @input="available = ''">
    <PFormItem v-slot="{ field }" name="username" :label="demo('用户名')" required :validator="checkUsername"
      :help="demo('输入 sakura 可查看用户名被占用时的提示。')">
      <PInput v-model="model.username" v-bind="field" autocomplete="username" />
    </PFormItem>
    <div style="display: flex; flex-wrap: wrap; gap: 8px">
      <PButton type="submit">{{ demo('检查用户名') }}</PButton>
      <PButton variant="secondary" @click="form?.clearValidate()">{{ demo('清除提示') }}</PButton>
    </div>
    <output v-if="available">{{ demo('用户名') }} {{ available }} {{ demo('可以使用') }}</output>
  </PForm>
</template>

<example framework="flutter">
final form = GlobalKey<PFormState>();
String available = '';
Future<String?> checkUsername(String value) async {
  if (!RegExp(r'^[a-z]{3,16}$').hasMatch(value)) return '请输入 3 到 16 个小写英文字母';
  await Future<void>.delayed(const Duration(milliseconds: 400));
  return value == 'sakura' ? '这个用户名已被使用，请换一个' : null;
}
// ---
SizedBox(width: 320, child: PForm(
  key: form,
  onSubmit: (data) => setState(() => available = data['username']!),
  children: [
    PFormItem(name: 'username', label: '用户名', required: true,
      help: '输入 sakura 可查看用户名被占用时的提示。', validator: checkUsername,
      child: PInput(autofillHints: const ['username'],
        onChanged: (_) => setState(() => available = ''))),
    Wrap(spacing: 8, runSpacing: 8, children: [
      PButton(onPressed: () => form.currentState!.submit(), child: const Text('检查用户名')),
      PButton(variant: PButtonVariant.secondary,
        onPressed: () => form.currentState!.clearValidate(), child: const Text('清除提示')),
    ]),
    if (available.isNotEmpty) Text('用户名 $available 可以使用'),
  ],
))
</example>

<example framework="nsh">
use puniyu_design::{form, form_item, input};
{
    let username = signal(String::new());
    let available = signal(String::new());
    let field = input(username).on_change(move |next| {
        username.set(next);
        available.set(String::new());
    });
    view().w_full().max_w(px(320.)).gap(px(8.))
        .child(form()
            .item(form_item("用户名", field).required(true)
                .help("输入 sakura 可查看用户名被占用时的提示。")
                .validator(|value| async move {
                    if !(3..=16).contains(&value.len()) || !value.bytes().all(|c| c.is_ascii_lowercase()) {
                        return Some("请输入 3 到 16 个小写英文字母".to_string());
                    }
                    timer(std::time::Duration::from_millis(400)).await;
                    (value == "sakura").then(|| "这个用户名已被使用，请换一个".to_string())
                }))
            .clear_validate_button()
            .on_submit(move || available.set(username.get())))
        .child(when(move || !available.get().is_empty(), move || {
            text(move || format!("用户名 {} 可以使用", available.get()))
        }))
}
</example>

<example framework="react">
import { useState } from 'react'
import { PButton, PForm, PFormItem, PInput } from '@puniyu/design/react'

async function checkUsername(value: string) {
  if (!/^[a-z]{3,16}$/.test(value)) return '请输入 3 到 16 个小写英文字母'
  await new Promise(resolve => setTimeout(resolve, 400))
  if (value === 'sakura') return '这个用户名已被使用，请换一个'
}

export default function Example() {
  const [username, setUsername] = useState('')
  const [available, setAvailable] = useState('')
  return <PForm style={{ width: 'min(100%, 320px)', minWidth: 0 }}
    onSubmit={() => setAvailable(username)} onInput={() => setAvailable('')}>
    <PFormItem name="username" label="用户名" required validator={checkUsername}
      help="输入 sakura 可查看用户名被占用时的提示。">
      {field => <PInput {...field} autoComplete="username" value={username}
        onChange={event => setUsername(event.currentTarget.value)} />}
    </PFormItem>
    <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
      <PButton type="submit">检查用户名</PButton>
      <PButton type="reset" variant="secondary">清除提示</PButton>
    </div>
    {available && <output>用户名 {available} 可以使用</output>}
  </PForm>
}
</example>
