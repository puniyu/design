<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '上传', group: '表单', order: 77 } satisfies PlaygroundMeta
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
  <span>{{ demo('仅在本地模拟上传，可多选 PNG 或 JPEG 图片，每张不超过 5 MiB。上传中可取消，取消后可重新上传。') }}</span>
  <PUpload multiple accept="image/png,image/jpeg" :max-size="5 * 1024 * 1024" :request="simulateUpload" />
</template>

<example framework="nsh">
use puniyu_design::{upload};
{
    view().gap(px(8.))
        .child(text("仅在本地模拟上传，可多选 PNG 或 JPEG 图片，每张不超过 5 MiB。上传中可取消，取消后可重新上传。"))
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
    <span>仅在本地模拟上传，可多选 PNG 或 JPEG 图片，每张不超过 5 MiB。上传中可取消，取消后可重新上传。</span>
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
    const Text('仅在本地模拟上传，可多选 PNG 或 JPEG 图片，每张不超过 5 MiB。上传中可取消，取消后可重新上传。'),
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
