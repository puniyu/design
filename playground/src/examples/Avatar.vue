<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'avatar.title', group: 'group.display', order: 115 } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { PAvatar } from '@puniyu/design/vue'

const image = 'data:image/svg+xml,' + encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40"><rect width="40" height="40" fill="#f2a7c3"/><circle cx="20" cy="15" r="8" fill="white"/><circle cx="20" cy="40" r="15" fill="white"/></svg>',
)
</script>

<template>
  <PAvatar size="sm" :text="demo('avatar.lin')" :alt="demo('avatar.linYao')" />
  <PAvatar :src="image" :alt="demo('avatar.profilePicture')" />
  <PAvatar size="lg" :alt="demo('avatar.xiaNing')">XN</PAvatar>
</template>

<example framework="react">
import { PAvatar } from '@puniyu/design/react'

const image = 'data:image/svg+xml,' + encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40"><rect width="40" height="40" fill="#f2a7c3"/><circle cx="20" cy="15" r="8" fill="white"/><circle cx="20" cy="40" r="15" fill="white"/></svg>',
)

export default function Example() {
  return <>
    <PAvatar size="sm" text="%%markup:avatar.lin%%" alt="%%markup:avatar.linYao%%" />
    <PAvatar src={image} alt="%%markup:avatar.profilePicture%%" />
    <PAvatar size="lg" alt="%%markup:avatar.xiaNing%%">XN</PAvatar>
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
        .child(avatar("%%rust:avatar.linYao%%").size(Size::Sm).text("%%rust:avatar.lin%%"))
        .child(avatar("%%rust:avatar.profilePicture%%").src(src))
        .child(avatar("%%rust:avatar.xiaNing%%").size(Size::Lg).text("XN"))
}
</example>

<example framework="flutter">
Wrap(
  spacing: 12,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: const [
    PAvatar(size: PSize.sm, text: '%%dart:avatar.lin%%', alt: '%%dart:avatar.linYao%%'),
    PAvatar(src: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACgAAAAoCAMAAAC7IEhfAAAADFBMVEXyqMP52OT99Pj///8K/9feAAAAdklEQVQ4y+2SQRKAIAwDSfL/PzsOBwWlrHdz3tlQ2tb+fIsca485Pd5wuUK5kvQAGgoLpSZwObsncNmdwG5sxG/EU/N/xJvhu+bX0/A98ugs3yqFvhtvJs9Q7pVMGJkwUktQUDgpVYCCwlFJQZXgrdslaNjcuw/IxAaR2jiLCAAAAABJRU5ErkJggg==', alt: '%%dart:avatar.profilePicture%%'),
    PAvatar(size: PSize.lg, alt: '%%dart:avatar.xiaNing%%', child: Text('XN')),
  ],
)
</example>
