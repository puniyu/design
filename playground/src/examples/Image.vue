<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'image.title', group: 'group.display', order: 116, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { vueLiteral } from '@/i18n/example'
import { escapeMarkup } from '@/components/Playground/definePlayground'
import { demo } from '@/locale'
import { computed } from 'vue'
import { PButton, PImage } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ width: { options: [160, 220, 280], default: 280 }, preview: true, broken: false })
const presets: { label: string, values: Partial<typeof values.value> }[] = [
  { get label() { return demo('image.previewFullImage') }, values: {} },
  { get label() { return demo('image.staticThumbnail') }, values: { width: 160, preview: false } },
  { get label() { return demo('image.loadFailed') }, values: { broken: true } },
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
const example = computed(() => `<PImage :src="broken ? 'data:,' : landscape" alt="${escapeMarkup(demo('image.valleyAtDusk'))}"${tokens.value.preview} style="width: ${tokens.value.width}px"><template #fallback>${escapeMarkup(demo('image.valleyImageUnavailable'))}</template></PImage>
<PButton variant="secondary" @click="broken = !broken">{{ broken ? ${vueLiteral(demo('image.restoreImage'))} : ${vueLiteral(demo('image.simulateLoadFailure'))} }}</PButton>`)
</script>

<template>
  <Playground v-model:values="values" :controls :presets :tokens :example :setup-code="setupCode" :imports="['PButton', 'PImage']">
    <PImage :src="values.broken ? 'data:,' : landscape" :alt="demo('image.valleyAtDusk')" :preview="values.preview" :style="{ width: values.width + 'px' }"><template #fallback>{{ demo('image.valleyImageUnavailable') }}</template></PImage>
    <PButton variant="secondary" @click="values.broken = !values.broken">{{ values.broken ? demo('image.restoreImage') : demo('image.simulateLoadFailure') }}</PButton>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PImage } from '@puniyu/design/react'

const landscape = %%landscape%%

export default function Example() {
  const [broken, setBroken] = useState(%%broken%%)
  return <>
    <PImage src={broken ? 'data:,' : landscape} alt="%%markup:image.valleyAtDusk%%" fallback="%%markup:image.valleyImageUnavailable%%"%%preview%% style={{ width: %%width%% }} />
    <PButton variant="secondary" onClick={() => setBroken(!broken)}>{broken ? '%%js:image.restoreImage%%' : '%%js:image.simulateLoadFailure%%'}</PButton>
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
            .child(puniyu_design::image(src, "%%rust:image.valleyAtDusk%%").fallback("%%rust:image.valleyImageUnavailable%%").width(%%nsh:width%% as f32).preview(%%nsh:preview%%))
            .child(button(if broken.get() { "%%rust:image.restoreImage%%" } else { "%%rust:image.simulateLoadFailure%%" })
                .variant(Variant::Secondary).on_press(move || broken.set(!broken.get())))
    })
}
</example>

<example framework="flutter">
bool broken = %%dart:broken%%;
final landscape = 'data:image/png;base64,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';
// ---
Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: [
    SizedBox(
      width: %%dart:width%%,
      child: PImage(src: broken ? 'data:,' : landscape, alt: '%%dart:image.valleyAtDusk%%', fallback: const Text('%%dart:image.valleyImageUnavailable%%'), preview: %%dart:preview%%),
    ),
    PButton(
      variant: PButtonVariant.secondary,
      onPressed: () => setState(() => broken = !broken),
      child: Text(broken ? '%%dart:image.restoreImage%%' : '%%dart:image.simulateLoadFailure%%'),
    ),
  ],
)
</example>
