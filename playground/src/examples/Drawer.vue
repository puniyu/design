<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '抽屉', group: '反馈', order: 151 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PDrawer, PButton } from '@puniyu/design/vue'

const open = ref(false)
const sides = { left: '左侧', right: '右侧', top: '顶部', bottom: '底部' }
const side = ref<keyof typeof sides>('right')
</script>

<template>
  <PButton v-for="(label, direction) in sides" :key="direction" variant="secondary"
    @click="side = direction; open = true">{{ demo(label) }}</PButton>
  <PDrawer v-model="open" :title="demo('文章详情')" :side>
    <template #body>{{ demo('这篇文章已保存为草稿，仅自己可见。') }}</template>
    <template #footer="{ close }">
      <PButton autofocus @click="close">{{ demo('知道了') }}</PButton>
    </template>
  </PDrawer>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PDrawer } from '@puniyu/design/react'

export default function Example() {
  const [open, setOpen] = useState(false)
  const sides = { left: '左侧', right: '右侧', top: '顶部', bottom: '底部' }
  const [side, setSide] = useState<keyof typeof sides>('right')
  return <>
    {(Object.keys(sides) as (keyof typeof sides)[]).map(direction => (
      <PButton key={direction} variant="secondary" onClick={() => {
        setSide(direction)
        setOpen(true)
      }}>{sides[direction]}</PButton>
    ))}
    <PDrawer open={open} onOpenChange={setOpen} title="文章详情" side={side}
      footer={close => <PButton ref={button => { if (button) button.autofocus = true }} onClick={close}>知道了</PButton>}>
      这篇文章已保存为草稿，仅自己可见。
    </PDrawer>
  </>
}
</example>

<example framework="flutter">
bool open = false;
void change(bool value) => setState(() => open = value);
PDrawerSide side = PDrawerSide.right;
static const sides = {PDrawerSide.left: '左侧', PDrawerSide.right: '右侧', PDrawerSide.top: '顶部', PDrawerSide.bottom: '底部'};
// ---
Wrap(spacing: 8, runSpacing: 8, children: [
  for (final item in sides.entries)
    PButton(variant: PButtonVariant.secondary, onPressed: () {
      side = item.key;
      change(true);
    }, child: Text(item.value)),
  PDrawer(open: open, onOpenChange: change, title: '文章详情', side: side,
    footer: (close) => PButton(onPressed: close, child: const Text('知道了')),
    child: const Text('这篇文章已保存为草稿，仅自己可见。')),
])
</example>

<example framework="nsh">
use puniyu_design::{DrawerSide, Variant, button, drawer};

{
    let mut row = view().flex_row().flex_wrap().gap(px(8.0));
    for (side, label) in [
        (DrawerSide::Left, "左侧"), (DrawerSide::Right, "右侧"),
        (DrawerSide::Top, "顶部"), (DrawerSide::Bottom, "底部"),
    ] {
        let open = signal(false);
        row = row
            .child(button(label).variant(Variant::Secondary).on_press(move || open.set(true)))
            .child(drawer(open, "文章详情").side(side)
                .body(|_| text("这篇文章已保存为草稿，仅自己可见。"))
                .footer(|close| button("知道了").on_press(move || close.close())));
    }
    row
}
</example>
