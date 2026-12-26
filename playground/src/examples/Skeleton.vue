<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '骨架屏', group: '反馈', order: 153 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PSkeleton, PButton } from '@puniyu/design/vue'

const loading = ref(true)
</script>

<template>
  <div style="display: grid; gap: 16px; width: min(100%, 320px)">
    <div :aria-busy="loading">
      <div v-if="loading" style="display: flex; align-items: center; gap: 12px">
        <PSkeleton circle />
        <PSkeleton :lines="3" radius="4px" />
      </div>
      <div v-else>{{ demo('小林 · 今天分享了《春日散步路线》') }}</div>
    </div>
    <span role="status">{{ loading ? demo('正在加载动态…') : demo('动态已加载') }}</span>
    <PButton @click="loading = !loading">{{ loading ? demo('完成加载') : demo('重新加载') }}</PButton>
  </div>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PSkeleton } from '@puniyu/design/react'

export default function Example() {
  const [loading, setLoading] = useState(true)
  return <div style={{ display: 'grid', gap: 16, width: 'min(100%, 320px)' }}>
    <div aria-busy={loading}>
      {loading ? <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
        <PSkeleton circle />
        <PSkeleton lines={3} radius="4px" />
      </div> : <div>小林 · 今天分享了《春日散步路线》</div>}
    </div>
    <span role="status">{loading ? '正在加载动态…' : '动态已加载'}</span>
    <PButton onClick={() => setLoading(!loading)}>{loading ? '完成加载' : '重新加载'}</PButton>
  </div>
}
</example>

<example framework="nsh">
use puniyu_design::{button, skeleton};

{
    let loading = signal(true);
    view().w_full().max_w(px(320.0)).gap(px(16.0))
        .child(view().accessibility_state(move || nsh_core::AccessibilityState {
            busy: loading.get(), ..Default::default()
        }).child(dynamic(move || {
            if loading.get() {
                view().flex_row().items_center().gap(px(12.0))
                    .child(skeleton().circle(true))
                    .child(view().flex_1().child(skeleton().lines(3).radius(4.0)))
                    .into_element()
            } else {
                text("小林 · 今天分享了《春日散步路线》").into_element()
            }
        })))
        .child(text(move || if loading.get() { "正在加载动态…" } else { "动态已加载" })
            .role(AccessibilityRole::Status))
        .child(dynamic(move || button(if loading.get() { "完成加载" } else { "重新加载" })
            .on_press(move || loading.set(!loading.get()))))
}
</example>

<example framework="flutter">
bool loading = true;
// ---
SizedBox(
  width: 320,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      if (loading)
        const Row(spacing: 12, children: [
          PSkeleton(circle: true),
          Expanded(child: PSkeleton(lines: 3, radius: 4)),
        ])
      else
        const Text('小林 · 今天分享了《春日散步路线》'),
      Semantics(liveRegion: true, child: Text(loading ? '正在加载动态…' : '动态已加载')),
      PButton(
        onPressed: () => setState(() => loading = !loading),
        child: Text(loading ? '完成加载' : '重新加载'),
      ),
    ],
  ),
)
</example>
