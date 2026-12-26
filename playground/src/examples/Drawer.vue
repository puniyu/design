<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'drawer.title', group: 'group.feedback', order: 151 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo, demoId } from '@/locale'
import { ref } from 'vue'
import { PDrawer, PButton } from '@puniyu/design/vue'

const open = ref(false)
const sides = { left: demoId('drawer.left'), right: demoId('drawer.right'), top: demoId('drawer.top'), bottom: demoId('drawer.bottom') }
const side = ref<keyof typeof sides>('right')
</script>

<template>
  <PButton v-for="(label, direction) in sides" :key="direction" variant="secondary"
    @click="side = direction; open = true">{{ demo(label) }}</PButton>
  <PDrawer v-model="open" :title="demo('drawer.articleDetails')" :side>
    <template #body>{{ demo('drawer.privateDraft') }}</template>
    <template #footer="{ close }">
      <PButton autofocus @click="close">{{ demo('drawer.gotIt') }}</PButton>
    </template>
  </PDrawer>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PDrawer } from '@puniyu/design/react'

export default function Example() {
  const [open, setOpen] = useState(false)
  const sides = { left: '%%js:drawer.left%%', right: '%%js:drawer.right%%', top: '%%js:drawer.top%%', bottom: '%%js:drawer.bottom%%' }
  const [side, setSide] = useState<keyof typeof sides>('right')
  return <>
    {(Object.keys(sides) as (keyof typeof sides)[]).map(direction => (
      <PButton key={direction} variant="secondary" onClick={() => {
        setSide(direction)
        setOpen(true)
      }}>{sides[direction]}</PButton>
    ))}
    <PDrawer open={open} onOpenChange={setOpen} title="%%markup:drawer.articleDetails%%" side={side}
      footer={close => <PButton ref={button => { if (button) button.autofocus = true }} onClick={close}>%%markup:drawer.gotIt%%</PButton>}>
      %%markup:drawer.privateDraft%%
    </PDrawer>
  </>
}
</example>

<example framework="flutter">
bool open = false;
void change(bool value) => setState(() => open = value);
PDrawerSide side = PDrawerSide.right;
static const sides = {PDrawerSide.left: '%%dart:drawer.left%%', PDrawerSide.right: '%%dart:drawer.right%%', PDrawerSide.top: '%%dart:drawer.top%%', PDrawerSide.bottom: '%%dart:drawer.bottom%%'};
// ---
Wrap(spacing: 8, runSpacing: 8, children: [
  for (final item in sides.entries)
    PButton(variant: PButtonVariant.secondary, onPressed: () {
      side = item.key;
      change(true);
    }, child: Text(item.value)),
  PDrawer(open: open, onOpenChange: change, title: '%%dart:drawer.articleDetails%%', side: side,
    footer: (close) => PButton(onPressed: close, child: const Text('%%dart:drawer.gotIt%%')),
    child: const Text('%%dart:drawer.privateDraft%%')),
])
</example>

<example framework="nsh">
use puniyu_design::{DrawerSide, Variant, button, drawer};

{
    let mut row = view().flex_row().flex_wrap().gap(px(8.0));
    for (side, label) in [
        (DrawerSide::Left, "%%rust:drawer.left%%"), (DrawerSide::Right, "%%rust:drawer.right%%"),
        (DrawerSide::Top, "%%rust:drawer.top%%"), (DrawerSide::Bottom, "%%rust:drawer.bottom%%"),
    ] {
        let open = signal(false);
        row = row
            .child(button(label).variant(Variant::Secondary).on_press(move || open.set(true)))
            .child(drawer(open, "%%rust:drawer.articleDetails%%").side(side)
                .body(|_| text("%%rust:drawer.privateDraft%%"))
                .footer(|close| button("%%rust:drawer.gotIt%%").on_press(move || close.close())));
    }
    row
}
</example>
