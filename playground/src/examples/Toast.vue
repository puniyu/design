<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'toast.title', group: 'group.feedback', order: 152 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PToast, PButton, PDialog, toast } from '@puniyu/design/vue'

const open = ref(false)
function save() {
  toast(demo('toast.draftSaved'), { type: 'success', duration: 3000 })
}
</script>

<template>
  <PToast />
  <PButton @click="save">{{ demo('toast.saveDraft') }}</PButton>
  <PButton variant="secondary" @click="open = true">{{ demo('toast.editArticle') }}</PButton>
  <PDialog v-model="open" :title="demo('toast.editArticle')">
    {{ demo('toast.editingHint') }}
    <template #footer>
      <PButton variant="secondary" @click="open = false">{{ demo('toast.off') }}</PButton>
      <PButton autofocus @click="save">{{ demo('toast.saveDraft') }}</PButton>
    </template>
  </PDialog>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PDialog, PToast, toast } from '@puniyu/design/react'

export default function Example() {
  const [open, setOpen] = useState(false)
  function save() {
    toast('%%js:toast.draftSaved%%', { type: 'success', duration: 3000 })
  }
  return <>
    <PToast />
    <PButton onClick={save}>%%markup:toast.saveDraft%%</PButton>
    <PButton variant="secondary" onClick={() => setOpen(true)}>%%markup:toast.editArticle%%</PButton>
    <PDialog open={open} onOpenChange={setOpen} title="%%markup:toast.editArticle%%" footer={close => <>
      <PButton variant="secondary" onClick={close}>%%markup:toast.off%%</PButton>
      <PButton autoFocus onClick={save}>%%markup:toast.saveDraft%%</PButton>
    </>}>
      %%markup:toast.editingHint%%
    </PDialog>
  </>
}
</example>

<example framework="flutter">
bool open = false;
void change(bool value) => setState(() => open = value);
void save() => toast('%%dart:toast.draftSaved%%', type: PToastType.success, duration: const Duration(seconds: 3));
// ---
Wrap(spacing: 8, runSpacing: 8, children: [
  const PToast(),
  PButton(onPressed: save, child: const Text('%%dart:toast.saveDraft%%')),
  PButton(variant: PButtonVariant.secondary, onPressed: () => change(true), child: const Text('%%dart:toast.editArticle%%')),
  PDialog(open: open, onOpenChange: change, title: '%%dart:toast.editArticle%%',
    footer: (close) => Wrap(spacing: 8, runSpacing: 8, children: [
      PButton(variant: PButtonVariant.secondary, onPressed: close, child: const Text('%%dart:toast.off%%')),
      PButton(onPressed: save, child: const Text('%%dart:toast.saveDraft%%')),
    ]),
    child: const Text('%%dart:toast.editingHint%%')),
])
</example>

<example framework="nsh">
use puniyu_design::{ToastOptions, ToastType, Variant, button, dialog, toast, toast_host};

{
    let open = signal(false);
    let save = || toast("%%rust:toast.draftSaved%%", ToastOptions { kind: ToastType::Success, duration: 3000 });
    view().flex_row().flex_wrap().gap(px(8.0))
        .child(toast_host())
        .child(button("%%rust:toast.saveDraft%%").on_press(save))
        .child(button("%%rust:toast.editArticle%%").variant(Variant::Secondary).on_press(move || open.set(true)))
        .child(dialog(open, "%%rust:toast.editArticle%%")
            .body(|_| text("%%rust:toast.editingHint%%"))
            .footer(move |close| view().flex_row().gap(px(8.0))
                .child(button("%%rust:toast.off%%").variant(Variant::Secondary).on_press(move || close.close()))
                .child(button("%%rust:toast.saveDraft%%").on_press(save))))
}
</example>
