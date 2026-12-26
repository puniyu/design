<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'pagination.title', group: 'group.navigation', order: 191 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { ref } from 'vue'
import { PPagination } from '@puniyu/design/vue'

const page = ref(3)
const total = ref<number | string>(86)
</script>

<template>
  <div class="sample">
    <label>{{ demo('pagination.totalArticles') }} <input v-model="total" type="number" min="0" max="999" /></label>
    <PPagination v-model="page" :total="Number(total)" :page-size="10" />
    <output>{{ demo('pagination.page').replace('{number}', String(page)) }}</output>
  </div>
</template>

<style scoped>
.sample {
  width: min(100%, 400px);
  min-width: 0;
  display: grid;
  gap: 12px;
}
</style>

<example framework="react">
import { useState } from 'react'
import { PPagination } from '@puniyu/design/react'

export default function Example() {
  const [page, setPage] = useState(3)
  const [total, setTotal] = useState('86')
  return <div style={{ width: 'min(100%, 400px)', minWidth: 0, display: 'grid', gap: 12 }}>
    <label>%%markup:pagination.totalArticles%% <input type="number" min="0" max="999" value={total}
      onChange={event => setTotal(event.currentTarget.value)} /></label>
    <PPagination value={page} onValueChange={setPage} total={Number(total)} pageSize={10} />
    <output>%%markup:pagination.page|{page}%%</output>
  </div>
}
</example>

<example framework="nsh">
use puniyu_design::{pagination, styles::color};

{
    let page = signal(3);
    let total = signal(String::from("86"));
    let border = color::BORDER_CONTROL;
    view().w_full().max_w(px(400.0)).gap(px(12.0))
        .child(text("%%rust:pagination.totalArticles%%"))
        .child(nsh_core::element::input().label("%%rust:pagination.totalArticles%%").keyboard_type(KeyboardType::Number)
            .min_h(px(36.0)).px(px(8.0)).border(px(1.0))
            .border_color(AdaptiveColor::rgb(border.light, border.dark))
            .value(total).on_change(move |s: &str| total.set(s.chars().filter(char::is_ascii_digit).take(3).collect())))
        .child(pagination(page, move || total.get().parse::<usize>().unwrap_or(0)).page_size(10))
        .child(text(move || format!("%%format:pagination.page|{}%%", page.get())))
}
</example>

<example framework="flutter">
int page = 3;
int total = 86;
// ---
SizedBox(width: 400, child: Column(mainAxisSize: MainAxisSize.min, spacing: 12, children: [
  TextFormField(
    initialValue: '86',
    decoration: const InputDecoration(labelText: '%%dart:pagination.totalArticles%%'),
    keyboardType: TextInputType.number,
    maxLength: 3,
    onChanged: (text) => setState(() => total = (int.tryParse(text) ?? 0).clamp(0, 999)),
  ),
  PPagination(
    value: page,
    total: total,
    pageSize: 10,
    onChanged: (value) => setState(() => page = value),
  ),
  Semantics(liveRegion: true, child: Text('%%dart:pagination.page|$page%%')),
]))
</example>
