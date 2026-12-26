<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '对话框', group: '反馈', order: 150 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PButton, PDialog } from '@puniyu/design/vue'

const open = ref(false)
</script>

<template>
  <PButton @click="open = true">{{ demo('发布文章') }}</PButton>
  <PDialog v-model="open" :title="demo('确认发布')">
    {{ demo('发布后，所有人都可以阅读这篇文章。') }}
    <template #footer>
      <PButton variant="secondary" autofocus @click="open = false">{{ demo('取消') }}</PButton>
      <PButton @click="open = false">{{ demo('确认发布') }}</PButton>
    </template>
  </PDialog>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PDialog } from '@puniyu/design/react'

export default function Example() {
  const [open, setOpen] = useState(false)
  return <>
    <PButton onClick={() => setOpen(true)}>发布文章</PButton>
    <PDialog open={open} onOpenChange={setOpen} title="确认发布" footer={close => <>
      <PButton variant="secondary" ref={button => { if (button) button.autofocus = true }} onClick={close}>取消</PButton>
      <PButton onClick={close}>确认发布</PButton>
    </>}>
      发布后，所有人都可以阅读这篇文章。
    </PDialog>
  </>
}
</example>

<example framework="flutter">
bool open = false;
void change(bool value) => setState(() => open = value);
// ---
Wrap(children: [
  PButton(onPressed: () => change(true), child: const Text('发布文章')),
  PDialog(open: open, onOpenChange: change, title: '确认发布',
    footer: (close) => Wrap(spacing: 8, runSpacing: 8, children: [
      PButton(variant: PButtonVariant.secondary, onPressed: close, child: const Text('取消')),
      PButton(onPressed: close, child: const Text('确认发布')),
    ]),
    child: const Text('发布后，所有人都可以阅读这篇文章。')),
])
</example>

<example framework="nsh">
use puniyu_design::{Variant, button, dialog};

{
    let open = signal(false);
    view()
        .child(button("发布文章").on_press(move || open.set(true)))
        .child(dialog(open, "确认发布")
            .body(|_| text("发布后，所有人都可以阅读这篇文章。"))
            .footer(|close| view().flex_row().gap(px(8.0))
                .child(button("取消").variant(Variant::Secondary).on_press(move || close.close()))
                .child(button("确认发布").on_press(move || close.close()))))
}
</example>
