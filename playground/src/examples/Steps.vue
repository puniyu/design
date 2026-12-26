<script lang="ts">
import type { PlaygroundMeta } from '@/components/Playground/definePlayground'

export const meta = { title: 'steps.title', group: 'group.display', order: 119, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed, watch } from 'vue'
import { PSteps } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'
import { definePlayground } from '@/components/Playground/definePlayground'

const { controls, values } = definePlayground({ step: [0, 1, 2], disablePublish: true })
const fields = computed(() => values.value.disablePublish ? { ...controls, step: [0, 1] } : controls)
const presets: { label: string, values: Partial<typeof values.value> }[] = [
  { get label() { return demo('steps.writing') }, values: { step: 0 } },
  { get label() { return demo('steps.readyToPublish') }, values: { step: 1, disablePublish: false } },
  { get label() { return demo('steps.published') }, values: { step: 2, disablePublish: false } },
]
const items = computed(() => [
  { label: demo('steps.write'), value: 0 },
  { label: demo('steps.preview'), value: 1 },
  { label: demo('steps.publish'), value: 2, disabled: values.value.disablePublish },
] as const)
const messages = ['steps.editArticleContent', 'steps.previewLayout', 'steps.articlePublished']
watch(() => values.value.disablePublish, disabled => {
  if (disabled && values.value.step === 2) values.value.step = 1
})

const tokens = computed(() => ({
  items: JSON.stringify(items.value),
  messages: JSON.stringify(messages.map(demo)),
  step: String(values.value.step),
}))
const setupCode = computed(() => `import { ref } from 'vue'

const items = ${tokens.value.items}
const messages = ${tokens.value.messages}
const step = ref<number>(${tokens.value.step})`)
const example = `<PSteps v-model="step" :items="items" />
<p>{{ messages[step] }}</p>`
</script>

<template>
  <Playground v-model:values="values" :controls="fields" :presets :tokens :example :setup-code="setupCode">
    <PSteps v-model="values.step" :items="items" />
    <p>{{ demo(messages[values.step]) }}</p>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PSteps } from '@puniyu/design/react'

const items = %%items%%
const messages = %%messages%%

export default function Example() {
  const [step, setStep] = useState(%%step%%)
  return <>
    <PSteps value={step} onValueChange={setStep} items={items} />
    <p>{messages[step]}</p>
  </>
}
</example>

<example framework="nsh">
use puniyu_design::{NavigationItem, steps};

{
    let step = signal(%%nsh:step%%);
    let messages = ["%%rust:steps.editArticleContent%%", "%%rust:steps.previewLayout%%", "%%rust:steps.articlePublished%%"];
    view().gap(px(12.0))
        .child(steps(step, [
            NavigationItem::new(0, "%%rust:steps.write%%"),
            NavigationItem::new(1, "%%rust:steps.preview%%"),
            NavigationItem::new(2, "%%rust:steps.publish%%").disabled(%%nsh:disablePublish%%),
        ]))
        .child(text(move || messages[step.get()]))
}
</example>

<example framework="flutter">
int step = %%dart:step%%;
// ---
Column(mainAxisSize: MainAxisSize.min, children: [
  PSteps<int>(
    value: step,
    items: const [
      PNavigationItem(label: '%%dart:steps.write%%', value: 0),
      PNavigationItem(label: '%%dart:steps.preview%%', value: 1),
      PNavigationItem(label: '%%dart:steps.publish%%', value: 2, disabled: %%dart:disablePublish%%),
    ],
    onChanged: (value) => setState(() => step = value),
  ),
  Text(%%dart:messages%%[step]),
])
</example>
