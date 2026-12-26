<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '轻提示', group: '反馈', order: 152 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PToast, PButton, PDialog, toast } from '@puniyu/design/vue'

const open = ref(false)
function save() {
  toast(demo('草稿已保存'), { type: 'success', duration: 3000 })
}
</script>

<template>
  <PToast />
  <PButton @click="save">{{ demo('保存草稿') }}</PButton>
  <PButton variant="secondary" @click="open = true">{{ demo('编辑文章') }}</PButton>
  <PDialog v-model="open" :title="demo('编辑文章')">
    {{ demo('保存后可以继续编辑。') }}
    <template #footer>
      <PButton variant="secondary" @click="open = false">{{ demo('关闭') }}</PButton>
      <PButton autofocus @click="save">{{ demo('保存草稿') }}</PButton>
    </template>
  </PDialog>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PDialog, PToast, toast } from '@puniyu/design/react'

export default function Example() {
  const [open, setOpen] = useState(false)
  function save() {
    toast('草稿已保存', { type: 'success', duration: 3000 })
  }
  return <>
    <PToast />
    <PButton onClick={save}>保存草稿</PButton>
    <PButton variant="secondary" onClick={() => setOpen(true)}>编辑文章</PButton>
    <PDialog open={open} onOpenChange={setOpen} title="编辑文章" footer={close => <>
      <PButton variant="secondary" onClick={close}>关闭</PButton>
      <PButton autoFocus onClick={save}>保存草稿</PButton>
    </>}>
      保存后可以继续编辑。
    </PDialog>
  </>
}
</example>

<example framework="flutter">
bool open = false;
void change(bool value) => setState(() => open = value);
void save() => toast('草稿已保存', type: PToastType.success, duration: const Duration(seconds: 3));
// ---
Wrap(spacing: 8, runSpacing: 8, children: [
  const PToast(),
  PButton(onPressed: save, child: const Text('保存草稿')),
  PButton(variant: PButtonVariant.secondary, onPressed: () => change(true), child: const Text('编辑文章')),
  PDialog(open: open, onOpenChange: change, title: '编辑文章',
    footer: (close) => Wrap(spacing: 8, runSpacing: 8, children: [
      PButton(variant: PButtonVariant.secondary, onPressed: close, child: const Text('关闭')),
      PButton(onPressed: save, child: const Text('保存草稿')),
    ]),
    child: const Text('保存后可以继续编辑。')),
])
</example>

<example framework="nsh">
use puniyu_design::{ToastOptions, ToastType, Variant, button, dialog, toast, toast_host};

{
    let open = signal(false);
    let save = || toast("草稿已保存", ToastOptions { kind: ToastType::Success, duration: 3000 });
    view().flex_row().flex_wrap().gap(px(8.0))
        .child(toast_host())
        .child(button("保存草稿").on_press(save))
        .child(button("编辑文章").variant(Variant::Secondary).on_press(move || open.set(true)))
        .child(dialog(open, "编辑文章")
            .body(|_| text("保存后可以继续编辑。"))
            .footer(move |close| view().flex_row().gap(px(8.0))
                .child(button("关闭").variant(Variant::Secondary).on_press(move || close.close()))
                .child(button("保存草稿").on_press(save))))
}
</example>
