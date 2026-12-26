<script lang="ts">
import { type PlaygroundMeta, sizes, type Size, formAttrs } from '@/components/Playground/definePlayground'

export const meta = { title: '按钮组', group: '基础', order: 16, custom: true } satisfies PlaygroundMeta
</script>

<script setup lang="ts">
import { demo } from '@/locale'
import { computed, ref } from 'vue'
import { PButton, PButtonGroup } from '@puniyu/design/vue'
import Playground from '@/components/Playground/index.vue'

const presets = ['空列表', '可撤销', '禁用'] as const
const count = ref(0)
const values = ref({ size: 'md' as Size, disabled: false })

function reset(preset: typeof presets[number] = presets[0]) {
  count.value = preset === '空列表' ? 0 : 3
  values.value = { size: 'md', disabled: preset === '禁用' }
}

const tokens = computed(() => ({
  count: String(count.value),
  attrs: formAttrs(values.value),
  flutterUndo: values.value.disabled ? 'true' : 'count == 0',
  undo: values.value.disabled ? '' : ' disabled={count === 0}',
}))

const setupCode = computed(() => `import { ref } from 'vue'

const count = ref(${count.value})`)

const example = computed(() => `<PButtonGroup aria-label="${demo('编辑操作')}">
  <PButton variant="secondary"${tokens.value.attrs} @click="count++">${demo('添加')}</PButton>
  <PButton variant="secondary"${tokens.value.attrs}${values.value.disabled ? '' : ' :disabled="count === 0"'} @click="count--">${demo('撤销')}</PButton>
</PButtonGroup>
<span>${demo('共')} {{ count }} ${demo('项')}</span>`)
</script>

<template>
  <Playground v-model:values="values" :controls="{ size: sizes, disabled: false }"
    :tokens="tokens" :imports="['PButtonGroup', 'PButton']" :example="example" :setup-code="setupCode" @reset="reset()">
    <template #default>
      <PButtonGroup :aria-label="demo('编辑操作')">
        <PButton variant="secondary" v-bind="values" @click="count++">{{ demo('添加') }}</PButton>
        <PButton variant="secondary" :size="values.size" :disabled="values.disabled || count === 0" @click="count--">{{ demo('撤销') }}</PButton>
      </PButtonGroup>
      <span>{{ demo('共') }} {{ count }} {{ demo('项') }}</span>
    </template>
    <template #presets>
      <PButton v-for="preset in presets" :key="preset" variant="secondary" @click="reset(preset)">{{ demo(preset) }}</PButton>
    </template>
  </Playground>
</template>

<example framework="react">
import { useState } from 'react'
import { PButton, PButtonGroup } from '@puniyu/design/react'

export default function Example() {
  const [count, setCount] = useState(%%count%%)
  return <>
    <PButtonGroup aria-label="编辑操作">
      <PButton variant="secondary"%%attrs%% onClick={() => setCount(count + 1)}>添加</PButton>
      <PButton variant="secondary"%%attrs%%%%undo%% onClick={() => setCount(count - 1)}>撤销</PButton>
    </PButtonGroup>
    <span>共 {count} 项</span>
  </>
}
</example>

<example framework="nsh">
use puniyu_design::{Size, Variant, button, button_group};

{
    let count = signal(%%count%%);
    let disabled = %%nsh:disabled%%;
    let size = Size::%%nshSize%%;
    view().gap(px(12.0))
        .child(button_group("编辑操作", [
            button("添加").variant(Variant::Secondary).size(size).disabled(disabled)
                .on_press(move || count.set(count.get() + 1)),
            button("撤销").variant(Variant::Secondary).size(size)
                .disabled(move || disabled || count.get() == 0)
                .on_press(move || count.set(count.get() - 1)),
        ]))
        .child(text(move || format!("共 {} 项", count.get())))
}
</example>

<example framework="flutter">
int count = %%dart:count%%;
// ---
Wrap(
  spacing: 12,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: [
    PButtonGroup(label: '编辑操作', children: [
      PButton(
        size: PSize.%%enum:size%%,
        variant: PButtonVariant.secondary,
        disabled: %%dart:disabled%%,
        onPressed: () => setState(() => count++),
        child: const Text('添加'),
      ),
      PButton(
        size: PSize.%%enum:size%%,
        variant: PButtonVariant.secondary,
        disabled: %%flutterUndo%%,
        onPressed: () => setState(() => count--),
        child: const Text('撤销'),
      ),
    ]),
    Text('共 $count 项'),
  ],
)
</example>
