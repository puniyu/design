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
