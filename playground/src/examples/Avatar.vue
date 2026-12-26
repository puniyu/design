<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '头像', group: '展示', order: 115 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { PAvatar } from '@puniyu/design/vue'

const image = 'data:image/svg+xml,' + encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40"><rect width="40" height="40" fill="#f2a7c3"/><circle cx="20" cy="15" r="8" fill="white"/><circle cx="20" cy="40" r="15" fill="white"/></svg>',
)
</script>

<template>
  <PAvatar size="sm" :text="demo('林')" :alt="demo('林遥')" />
  <PAvatar :src="image" :alt="demo('个人头像')" />
  <PAvatar size="lg" :alt="demo('夏宁')">XN</PAvatar>
</template>

<example framework="react">
import { PAvatar } from '@puniyu/design/react'

const image = 'data:image/svg+xml,' + encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40"><rect width="40" height="40" fill="#f2a7c3"/><circle cx="20" cy="15" r="8" fill="white"/><circle cx="20" cy="40" r="15" fill="white"/></svg>',
)

export default function Example() {
  return <>
    <PAvatar size="sm" text="林" alt="林遥" />
    <PAvatar src={image} alt="个人头像" />
    <PAvatar size="lg" alt="夏宁">XN</PAvatar>
  </>
}
</example>

<example framework="nsh">
use puniyu_design::{Size, avatar};

{
    let mut pixels = Vec::new();
    for y in 0i32..40 {
        for x in 0i32..40 {
            let dx = (x - 20).pow(2);
            let person = dx + (y - 15).pow(2) <= 64 || dx + (y - 40).pow(2) <= 225;
            pixels.extend(if person { [255; 4] } else { [242, 167, 195, 255] });
        }
    }
    let src = nsh_core::element::ImageSrc::rgba(40, 40, pixels);
    view().flex_row().items_center().gap(px(12.0))
        .child(avatar("林遥").size(Size::Sm).text("林"))
        .child(avatar("个人头像").src(src))
        .child(avatar("夏宁").size(Size::Lg).text("XN"))
}
</example>

<example framework="flutter">
Wrap(
  spacing: 12,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: const [
    PAvatar(size: PSize.sm, text: '林', alt: '林遥'),
    PAvatar(src: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACgAAAAoCAMAAAC7IEhfAAAADFBMVEXyqMP52OT99Pj///8K/9feAAAAdklEQVQ4y+2SQRKAIAwDSfL/PzsOBwWlrHdz3tlQ2tb+fIsca485Pd5wuUK5kvQAGgoLpSZwObsncNmdwG5sxG/EU/N/xJvhu+bX0/A98ugs3yqFvhtvJs9Q7pVMGJkwUktQUDgpVYCCwlFJQZXgrdslaNjcuw/IxAaR2jiLCAAAAABJRU5ErkJggg==', alt: '个人头像'),
    PAvatar(size: PSize.lg, alt: '夏宁', child: Text('XN')),
  ],
)
</example>
