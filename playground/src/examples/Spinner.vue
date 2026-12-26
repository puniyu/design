<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'spinner.title', group: 'group.feedback', order: 130, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { demo } from '@/locale'
import { PSpinner } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const labels = ['spinner.loadingArticle', 'spinner.savingDraft', 'spinner.uploadingImage']
const controls = computed(() => ({ label: labels.map(demo) }))
const selected = ref(0)
const values = computed({
  get: () => ({ label: controls.value.label[selected.value] }),
  set: value => {
    selected.value = controls.value.label.indexOf(value.label)
  },
})
</script>

<template>
  <Playground :component="PSpinner" :controls v-model:values="values" />
</template>

<example framework="react">
import { PSpinner } from '@puniyu/design/react'

export default function Example() {
  return <PSpinner%%attrs%% />
}
</example>

<example framework="nsh">
use puniyu_design::{spinner};

spinner().label(%%nsh:label%%)
</example>

<example framework="flutter">
PSpinner(label: %%dart:label%%)
</example>
