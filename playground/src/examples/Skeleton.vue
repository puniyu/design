<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'skeleton.title', group: 'group.feedback', order: 153 } satisfies PlaygroundMeta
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
      <div v-else>{{ demo('skeleton.feedItem') }}</div>
    </div>
    <span role="status">{{ loading ? demo('skeleton.loadingFeed') : demo('skeleton.feedLoaded') }}</span>
    <PButton @click="loading = !loading">{{ loading ? demo('skeleton.finishLoading') : demo('skeleton.reload') }}</PButton>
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
      </div> : <div>%%markup:skeleton.feedItem%%</div>}
    </div>
    <span role="status">{loading ? '%%js:skeleton.loadingFeedLabel%%…' : '%%js:skeleton.feedLoaded%%'}</span>
    <PButton onClick={() => setLoading(!loading)}>{loading ? '%%js:skeleton.finishLoading%%' : '%%js:skeleton.reload%%'}</PButton>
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
                text("%%rust:skeleton.feedItem%%").into_element()
            }
        })))
        .child(text(move || if loading.get() { "%%rust:skeleton.loadingFeedLabel%%…" } else { "%%rust:skeleton.feedLoaded%%" })
            .role(AccessibilityRole::Status))
        .child(dynamic(move || button(if loading.get() { "%%rust:skeleton.finishLoading%%" } else { "%%rust:skeleton.reload%%" })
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
        const Text('%%dart:skeleton.feedItem%%'),
      Semantics(liveRegion: true, child: Text(loading ? '%%dart:skeleton.loadingFeedLabel%%…' : '%%dart:skeleton.feedLoaded%%')),
      PButton(
        onPressed: () => setState(() => loading = !loading),
        child: Text(loading ? '%%dart:skeleton.finishLoading%%' : '%%dart:skeleton.reload%%'),
      ),
    ],
  ),
)
</example>
