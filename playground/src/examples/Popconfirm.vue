<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '气泡确认框', group: '浮层', order: 185 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PPopconfirm } from '@puniyu/design/vue'

const pinned = ref(false)
const status = ref('未置顶')

function confirm() {
  pinned.value = !pinned.value
  status.value = pinned.value ? '已置顶' : '已取消置顶'
}
</script>

<template>
  <PPopconfirm :title="pinned ? demo('取消置顶这篇文章？') : demo('将这篇文章置顶？')"
    @confirm="confirm" @cancel="status = '已取消操作'">
    {{ pinned ? demo('取消置顶') : demo('置顶文章') }}
  </PPopconfirm>
  <span role="status">{{ demo(status) }}</span>
</template>

<example framework="react">
import { useState } from 'react'
import { PPopconfirm } from '@puniyu/design/react'

export default function Example() {
  const [pinned, setPinned] = useState(false)
  const [status, setStatus] = useState('未置顶')
  function confirm() {
    setPinned(!pinned)
    setStatus(pinned ? '已取消置顶' : '已置顶')
  }
  return <>
    <PPopconfirm title={pinned ? '取消置顶这篇文章？' : '将这篇文章置顶？'}
      onConfirm={confirm} onCancel={() => setStatus('已取消操作')}>
      {pinned ? '取消置顶' : '置顶文章'}
    </PPopconfirm>
    <span role="status">{status}</span>
  </>
}
</example>

<example framework="flutter">
bool pinned = false;
String status = '未置顶';
// ---
Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
  PPopconfirm(title: pinned ? '取消置顶这篇文章？' : '将这篇文章置顶？',
    onConfirm: () => setState(() {
      pinned = !pinned;
      status = pinned ? '已置顶' : '已取消置顶';
    }),
    onCancel: () => setState(() => status = '已取消操作'),
    child: Text(pinned ? '取消置顶' : '置顶文章')),
  Semantics(liveRegion: true, child: Text(status)),
])
</example>

<example framework="nsh">
use puniyu_design::{popconfirm};

{
    let pinned = signal(false);
    let status = signal("未置顶");
    view().flex_row().items_center().gap(px(8.0))
        .child(popconfirm(
            move || if pinned.get() { "取消置顶" } else { "置顶文章" },
            move || if pinned.get() { "取消置顶这篇文章？" } else { "将这篇文章置顶？" },
        )
        .on_confirm(move || {
            pinned.update(|value| *value = !*value);
            status.set(if pinned.get() { "已置顶" } else { "已取消置顶" });
        })
        .on_cancel(move || status.set("已取消操作")))
        .child(text(move || status.get()).role(AccessibilityRole::Status))
}
</example>
