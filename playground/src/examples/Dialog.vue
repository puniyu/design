<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'dialog.title', group: 'group.feedback', order: 150 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PButton, PDialog } from '@puniyu/design/vue'

const open = ref(false)
</script>

<template>
  <PButton @click="open = true">{{ demo('dialog.publishArticle') }}</PButton>
  <PDialog v-model="open" :title="demo('dialog.confirmPublication')">
    {{ demo('dialog.publicationNotice') }}
    <template #footer>
      <PButton variant="secondary" autofocus @click="open = false">{{ demo('dialog.cancel') }}</PButton>
      <PButton @click="open = false">{{ demo('dialog.confirmPublication') }}</PButton>
    </template>
  </PDialog>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PDialog } from '@puniyu/design/react'

export default function Example() {
  const [open, setOpen] = useState(false)
  return <>
    <PButton onClick={() => setOpen(true)}>%%markup:dialog.publishArticle%%</PButton>
    <PDialog open={open} onOpenChange={setOpen} title="%%markup:dialog.confirmPublication%%" footer={close => <>
      <PButton variant="secondary" ref={button => { if (button) button.autofocus = true }} onClick={close}>%%markup:dialog.cancel%%</PButton>
      <PButton onClick={close}>%%markup:dialog.confirmPublication%%</PButton>
    </>}>
      %%markup:dialog.publicationNotice%%
    </PDialog>
  </>
}
</example>

<example framework="flutter">
bool open = false;
void change(bool value) => setState(() => open = value);
// ---
Wrap(children: [
  PButton(onPressed: () => change(true), child: const Text('%%dart:dialog.publishArticle%%')),
  PDialog(open: open, onOpenChange: change, title: '%%dart:dialog.confirmPublication%%',
    footer: (close) => Wrap(spacing: 8, runSpacing: 8, children: [
      PButton(variant: PButtonVariant.secondary, onPressed: close, child: const Text('%%dart:dialog.cancel%%')),
      PButton(onPressed: close, child: const Text('%%dart:dialog.confirmPublication%%')),
    ]),
    child: const Text('%%dart:dialog.publicationNotice%%')),
])
</example>

<example framework="nsh">
use puniyu_design::{Variant, button, dialog};

{
    let open = signal(false);
    view()
        .child(button("%%rust:dialog.publishArticle%%").on_press(move || open.set(true)))
        .child(dialog(open, "%%rust:dialog.confirmPublication%%")
            .body(|_| text("%%rust:dialog.publicationNotice%%"))
            .footer(|close| view().flex_row().gap(px(8.0))
                .child(button("%%rust:dialog.cancel%%").variant(Variant::Secondary).on_press(move || close.close()))
                .child(button("%%rust:dialog.confirmPublication%%").on_press(move || close.close()))))
}
</example>
