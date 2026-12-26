<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'popconfirm.title', group: 'group.overlays', order: 185 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo, demoId } from '@/locale'
import { ref } from 'vue'
import { PPopconfirm } from '@puniyu/design/vue'

const pinned = ref(false)
const status = ref(demoId('popconfirm.unpinned'))

function confirm() {
  pinned.value = !pinned.value
  status.value = pinned.value ? demoId('popconfirm.pinned') : demoId('popconfirm.pinRemoved')
}
</script>

<template>
  <PPopconfirm :title="pinned ? demo('popconfirm.unpinThisArticle') : demo('popconfirm.pinThisArticle')"
    @confirm="confirm" @cancel="status = demoId('popconfirm.actionCanceled')">
    {{ pinned ? demo('popconfirm.unpin') : demo('popconfirm.pinArticle') }}
  </PPopconfirm>
  <span role="status">{{ demo(status) }}</span>
</template>

<example framework="react">
import { useState } from 'react'
import { PPopconfirm } from '@puniyu/design/react'

export default function Example() {
  const [pinned, setPinned] = useState(false)
  const [status, setStatus] = useState('%%js:popconfirm.unpinned%%')
  function confirm() {
    setPinned(!pinned)
    setStatus(pinned ? '%%js:popconfirm.pinRemoved%%' : '%%js:popconfirm.pinned%%')
  }
  return <>
    <PPopconfirm title={pinned ? '%%js:popconfirm.unpinThisArticle%%' : '%%js:popconfirm.pinThisArticle%%'}
      onConfirm={confirm} onCancel={() => setStatus('%%js:popconfirm.actionCanceled%%')}>
      {pinned ? '%%js:popconfirm.unpin%%' : '%%js:popconfirm.pinArticle%%'}
    </PPopconfirm>
    <span role="status">{status}</span>
  </>
}
</example>

<example framework="flutter">
bool pinned = false;
String status = '%%dart:popconfirm.unpinned%%';
// ---
Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
  PPopconfirm(title: pinned ? '%%dart:popconfirm.unpinThisArticle%%' : '%%dart:popconfirm.pinThisArticle%%',
    onConfirm: () => setState(() {
      pinned = !pinned;
      status = pinned ? '%%dart:popconfirm.pinned%%' : '%%dart:popconfirm.pinRemoved%%';
    }),
    onCancel: () => setState(() => status = '%%dart:popconfirm.actionCanceled%%'),
    child: Text(pinned ? '%%dart:popconfirm.unpin%%' : '%%dart:popconfirm.pinArticle%%')),
  Semantics(liveRegion: true, child: Text(status)),
])
</example>

<example framework="nsh">
use puniyu_design::{popconfirm};

{
    let pinned = signal(false);
    let status = signal("%%rust:popconfirm.unpinned%%");
    view().flex_row().items_center().gap(px(8.0))
        .child(popconfirm(
            move || if pinned.get() { "%%rust:popconfirm.unpin%%" } else { "%%rust:popconfirm.pinArticle%%" },
            move || if pinned.get() { "%%rust:popconfirm.unpinThisArticle%%" } else { "%%rust:popconfirm.pinThisArticle%%" },
        )
        .on_confirm(move || {
            pinned.update(|value| *value = !*value);
            status.set(if pinned.get() { "%%rust:popconfirm.pinned%%" } else { "%%rust:popconfirm.pinRemoved%%" });
        })
        .on_cancel(move || status.set("%%rust:popconfirm.actionCanceled%%")))
        .child(text(move || status.get()).role(AccessibilityRole::Status))
}
</example>
