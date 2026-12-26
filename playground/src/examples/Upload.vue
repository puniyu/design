<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'upload.title', group: 'group.form', order: 77 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { PUpload } from '@puniyu/design/vue'

function simulateUpload(_file: File, signal: AbortSignal) {
  return new Promise<void>((resolve, reject) => {
    const timer = window.setTimeout(resolve, 3000)
    signal.addEventListener('abort', () => {
      window.clearTimeout(timer)
      reject(signal.reason)
    }, { once: true })
  })
}
</script>

<template>
  <span>{{ demo('upload.uploadHint') }}</span>
  <PUpload multiple accept="image/png,image/jpeg" :max-size="5 * 1024 * 1024" :request="simulateUpload" />
</template>

<example framework="nsh">
use puniyu_design::{upload};
{
    view().gap(px(8.))
        .child(text("%%rust:upload.uploadHint%%"))
        .child(upload(|_| async {
            timer(std::time::Duration::from_secs(3)).await;
            Ok(())
        }).multiple(true).accept("image/png,image/jpeg").max_size(5 * 1024 * 1024))
}
</example>

<example framework="react">
import { PUpload } from '@puniyu/design/react'

function simulateUpload(_file: File, signal: AbortSignal) {
  return new Promise<void>((resolve, reject) => {
    const timer = window.setTimeout(resolve, 3000)
    signal.addEventListener('abort', () => {
      window.clearTimeout(timer)
      reject(signal.reason)
    }, { once: true })
  })
}

export default function Example() {
  return <>
    <span>%%markup:upload.uploadHint%%</span>
    <PUpload multiple accept="image/png,image/jpeg" maxSize={5 * 1024 * 1024} request={simulateUpload} />
  </>
}
</example>

<example framework="flutter">
Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 8,
  children: [
    const Text('%%dart:upload.uploadHint%%'),
    PUpload(
      multiple: true,
      accept: 'image/png,image/jpeg',
      maxSize: 5 * 1024 * 1024,
      request: (file, cancelled) {
        final done = Completer<void>();
        final timer = Timer(const Duration(seconds: 3), done.complete);
        cancelled.then((_) {
          timer.cancel();
          if (!done.isCompleted) done.complete();
        });
        return done.future;
      },
    ),
  ],
)
</example>
