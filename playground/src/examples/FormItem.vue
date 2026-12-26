<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'formItem.title', group: 'group.form', order: 72 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { reactive, ref, useTemplateRef } from 'vue'
import { PButton, PForm, PFormItem, PInput } from '@puniyu/design/vue'

const form = useTemplateRef('form')
const available = ref('')
const model = reactive({ username: '' })

async function checkUsername(value: unknown) {
  if (!/^[a-z]{3,16}$/.test(String(value))) return demo('formItem.enter3To16Lowercase')
  await new Promise(resolve => setTimeout(resolve, 400))
  if (value === 'sakura') return demo('formItem.usernameTaken')
}
</script>

<template>
  <PForm style="width: min(100%, 320px); min-width: 0" ref="form" :model @submit="available = model.username" @input="available = ''">
    <PFormItem v-slot="{ field }" name="username" :label="demo('formItem.username')" required :validator="checkUsername"
      :help="demo('formItem.usernameHelp')">
      <PInput v-model="model.username" v-bind="field" autocomplete="username" />
    </PFormItem>
    <div style="display: flex; flex-wrap: wrap; gap: 8px">
      <PButton type="submit">{{ demo('formItem.checkUsername') }}</PButton>
      <PButton variant="secondary" @click="form?.clearValidate()">{{ demo('formItem.clearMessage') }}</PButton>
    </div>
    <output v-if="available">{{ demo('formItem.username') }} {{ available }} {{ demo('formItem.isAvailable') }}</output>
  </PForm>
</template>

<example framework="flutter">
final form = GlobalKey<PFormState>();
String available = '';
Future<String?> checkUsername(String value) async {
  if (!RegExp(r'^[a-z]{3,16}$').hasMatch(value)) return '%%dart:formItem.enter3To16Lowercase%%';
  await Future<void>.delayed(const Duration(milliseconds: 400));
  return value == 'sakura' ? '%%dart:formItem.usernameTaken%%' : null;
}
// ---
SizedBox(width: 320, child: PForm(
  key: form,
  onSubmit: (data) => setState(() => available = data['username']!),
  children: [
    PFormItem(name: 'username', label: '%%dart:formItem.username%%', required: true,
      help: '%%dart:formItem.enter%% sakura %%dart:formItem.usernameHelpSuffix%%', validator: checkUsername,
      child: PInput(autofillHints: const ['username'],
        onChanged: (_) => setState(() => available = ''))),
    Wrap(spacing: 8, runSpacing: 8, children: [
      PButton(onPressed: () => form.currentState!.submit(), child: const Text('%%dart:formItem.checkUsername%%')),
      PButton(variant: PButtonVariant.secondary,
        onPressed: () => form.currentState!.clearValidate(), child: const Text('%%dart:formItem.clearMessage%%')),
    ]),
    if (available.isNotEmpty) Text('%%dart:formItem.username%% $available %%dart:formItem.isAvailable%%'),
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
            .item(form_item("%%rust:formItem.username%%", field).required(true)
                .help("%%rust:formItem.enter%% sakura %%rust:formItem.usernameHelpSuffix%%")
                .validator(|value| async move {
                    if !(3..=16).contains(&value.len()) || !value.bytes().all(|c| c.is_ascii_lowercase()) {
                        return Some("%%rust:formItem.enter3To16Lowercase%%".to_string());
                    }
                    timer(std::time::Duration::from_millis(400)).await;
                    (value == "sakura").then(|| "%%rust:formItem.usernameTaken%%".to_string())
                }))
            .clear_validate_button()
            .on_submit(move || available.set(username.get())))
        .child(when(move || !available.get().is_empty(), move || {
            text(move || format!("%%format:formItem.username%% {} %%format:formItem.isAvailable%%", available.get()))
        }))
}
</example>

<example framework="react">
import { useState } from 'react'
import { PButton, PForm, PFormItem, PInput } from '@puniyu/design/react'

async function checkUsername(value: string) {
  if (!/^[a-z]{3,16}$/.test(value)) return '%%js:formItem.enter3To16Lowercase%%'
  await new Promise(resolve => setTimeout(resolve, 400))
  if (value === 'sakura') return '%%js:formItem.usernameTaken%%'
}

export default function Example() {
  const [username, setUsername] = useState('')
  const [available, setAvailable] = useState('')
  return <PForm style={{ width: 'min(100%, 320px)', minWidth: 0 }}
    onSubmit={() => setAvailable(username)} onInput={() => setAvailable('')}>
    <PFormItem name="username" label="%%markup:formItem.username%%" required validator={checkUsername}
      help="%%markup:formItem.enter%% sakura %%markup:formItem.usernameHelpSuffix%%">
      {field => <PInput {...field} autoComplete="username" value={username}
        onChange={event => setUsername(event.currentTarget.value)} />}
    </PFormItem>
    <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
      <PButton type="submit">%%markup:formItem.checkUsername%%</PButton>
      <PButton type="reset" variant="secondary">%%markup:formItem.clearMessage%%</PButton>
    </div>
    {available && <output>%%markup:formItem.username%% {available} %%markup:formItem.isAvailable%%</output>}
  </PForm>
}
</example>
