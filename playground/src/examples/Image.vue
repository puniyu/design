<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: '图片', group: '展示', order: 116, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { computed } from 'vue'
import { PButton, PImage } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ width: { options: [160, 220, 280], default: 280 }, preview: true, broken: false })
const presets: { label: string, values: Partial<typeof values.value> }[] = [
  { label: '预览大图', values: {} },
  { label: '静态缩略图', values: { width: 160, preview: false } },
  { label: '加载失败', values: { broken: true } },
]

const landscape = 'data:image/svg+xml,' + encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" width="960" height="540" viewBox="0 0 960 540">' +
  '<rect width="960" height="540" fill="#ffe6dc"/><circle cx="675" cy="167" r="86" fill="#ec8875"/>' +
  '<path fill="#ba8196" d="M0 345 250 108 614 444 960 200V540H0Z"/>' +
  '<path fill="#614766" d="M0 420Q285 505 520 357T960 326V540H0Z"/></svg>',
)

const tokens = computed(() => ({
  broken: String(values.value.broken),
  landscape: JSON.stringify(landscape),
  preview: values.value.preview ? ' preview' : '',
  width: String(values.value.width),
}))
const setupCode = computed(() => `import { ref } from 'vue'

const landscape = ${tokens.value.landscape}
const broken = ref(${tokens.value.broken})`)
const example = computed(() => `<PImage :src="broken ? 'data:,' : landscape" alt="暮色中的山谷"${tokens.value.preview} style="width: ${tokens.value.width}px" />
<PButton variant="secondary" @click="broken = !broken">{{ broken ? '恢复图片' : '模拟加载失败' }}</PButton>`)
</script>

<template>
  <Playground v-model:values="values" :controls :presets :tokens :example :setup-code="setupCode" :imports="['PButton', 'PImage']">
    <PImage :src="values.broken ? 'data:,' : landscape" alt="暮色中的山谷" :preview="values.preview" :style="{ width: values.width + 'px' }" />
    <PButton variant="secondary" @click="values.broken = !values.broken">{{ values.broken ? '恢复图片' : '模拟加载失败' }}</PButton>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PImage } from '@puniyu/design/react'

const landscape = %%landscape%%

export default function Example() {
  const [broken, setBroken] = useState(%%broken%%)
  return <>
    <PImage src={broken ? 'data:,' : landscape} alt="暮色中的山谷"%%preview%% style={{ width: %%width%% }} />
    <PButton variant="secondary" onClick={() => setBroken(!broken)}>{broken ? '恢复图片' : '模拟加载失败'}</PButton>
  </>
}
</example>

<example framework="nsh">
use puniyu_design::{Variant, button};

{
    let mut pixels = Vec::with_capacity(960 * 540 * 4);
    for y in 0..540 {
        for x in 0..960 {
            let (x, y) = (x as f32, y as f32);
            let ridge = if x < 250.0 { 345.0 - x * 237.0 / 250.0 }
                else if x < 614.0 { 108.0 + (x - 250.0) * 336.0 / 364.0 }
                else { 444.0 - (x - 614.0) * 244.0 / 346.0 };
            let t = if x < 520.0 { (570.0 - (324900.0 - 200.0 * x).sqrt()) / 100.0 }
                else { (470.0 - (220900.0 - 120.0 * (x - 520.0)).sqrt()) / 60.0 };
            let valley = if x < 520.0 { 420.0 + 170.0 * t - 233.0 * t * t }
                else { 357.0 - 296.0 * t + 265.0 * t * t };
            let color = if y >= valley { [97, 71, 102, 255] }
                else if y >= ridge { [186, 129, 150, 255] }
                else if (x - 675.0).powi(2) + (y - 167.0).powi(2) <= 86.0 * 86.0 { [236, 136, 117, 255] }
                else { [255, 230, 220, 255] };
            pixels.extend(color);
        }
    }
    let landscape = nsh_core::element::ImageSrc::rgba(960, 540, pixels);
    let broken = signal(%%nsh:broken%%);
    dynamic(move || {
        let src = if broken.get() { "".into() } else { landscape.clone() };
        view().gap(px(12.0))
            .child(puniyu_design::image(src, "暮色中的山谷").width(%%nsh:width%% as f32).preview(%%nsh:preview%%))
            .child(button(if broken.get() { "恢复图片" } else { "模拟加载失败" })
                .variant(Variant::Secondary).on_press(move || broken.set(!broken.get())))
    })
}
</example>
